from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, EmailStr, Field, ConfigDict
from sqlalchemy.orm import Session
from typing import Optional, Dict
import hashlib
import secrets
from threading import Lock
import time
import os

from app.db.session import get_db
from app.models.models import UserModel, ProfileModel, ReferralModel, generate_referral_code
from app.core.security import hash_password, verify_password, create_access_token
from app.core.deps import get_current_user

router = APIRouter()

# In-memory OTP storage for verification challenges: {phone_normalized: {"otp": code, "expires": timestamp}}
_OTP_STORE: Dict[str, Dict[str, any]] = {}


def normalize_phone(phone: str) -> str:
    """Normalize phone number to digits only with optional leading +."""
    cleaned = "".join(c for c in phone if c.isdigit() or c == "+")
    return cleaned


def hash_phone(phone: str) -> str:
    """Produce deterministic SHA-256 hash of normalized phone number for privacy-preserving lookup."""
    norm = normalize_phone(phone)
    if not norm:
        return ""
    return hashlib.sha256(norm.encode("utf-8")).hexdigest()


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=6)
    full_name: str
    username: str
    phone: Optional[str] = ""
    referral_code: Optional[str] = None


class LoginRequest(BaseModel):
    email: str  # Can be email or username
    password: str


class GoogleAuthRequest(BaseModel):
    id_token: str
    email: Optional[str] = None
    full_name: Optional[str] = None
    photo_url: Optional[str] = None
    referral_code: Optional[str] = None


class PhoneSendOtpRequest(BaseModel):
    phone: str


class PhoneVerifyOtpRequest(BaseModel):
    phone: str
    otp: str


class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    email: str
    username: str
    full_name: str
    phone: str
    referral_code: str = ""
    photo_url: str
    bio: str
    rider_level: str
    xp: int
    distance_km: float
    total_rides: int


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(body: RegisterRequest, db: Session = Depends(get_db)):
    """Register a new RiderMate rider account with bcrypt password hashing."""
    normalized_email = body.email.strip().lower()
    normalized_username = body.username.strip().lower()

    # Check for existing email or username
    existing_user = db.query(UserModel).filter(
        (UserModel.email == normalized_email) | (UserModel.username == normalized_username)
    ).first()
    if existing_user:
        if existing_user.email == normalized_email:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email already registered")
        else:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Username already taken")

    # Check referral code if provided
    referrer_id = None
    if body.referral_code:
        ref_code = body.referral_code.strip().upper()
        referrer = db.query(UserModel).filter(UserModel.referral_code == ref_code).first()
        if referrer:
            referrer_id = referrer.id

    p_hash = hash_phone(body.phone) if body.phone else ""

    # Hash password and create user
    user = UserModel(
        email=normalized_email,
        username=normalized_username,
        full_name=body.full_name.strip(),
        phone=body.phone or "",
        phone_hash=p_hash,
        referred_by=referrer_id,
        password_hash=hash_password(body.password),
    )
    db.add(user)
    db.flush()

    if referrer_id:
        referral_record = ReferralModel(
            referrer_id=referrer_id,
            referred_id=user.id,
            referral_code=body.referral_code.strip().upper(),
            status="converted",
        )
        db.add(referral_record)

    # Create associated default profile
    profile = ProfileModel(
        user_id=user.id,
        avatar_url="",
        preferred_units="metric",
        preferred_theme="dark",
        language="en",
    )
    db.add(profile)
    db.commit()
    db.refresh(user)

    token = create_access_token(subject=user.id)
    return TokenResponse(
        access_token=token,
        token_type="bearer",
        user=UserResponse.model_validate(user),
    )


@router.post("/login", response_model=TokenResponse)
def login(body: LoginRequest, db: Session = Depends(get_db)):
    """Authenticate rider via email/username and password, returning JWT access token."""
    login_id = body.email.strip().lower()

    user = db.query(UserModel).filter(
        (UserModel.email == login_id) | (UserModel.username == login_id)
    ).first()

    if not user or not verify_password(body.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email/username or password",
        )

    token = create_access_token(subject=user.id, password_verified=True)
    return TokenResponse(
        access_token=token,
        token_type="bearer",
        user=UserResponse.model_validate(user),
    )


def verified_google_identity(raw_token: str):
    audience = os.environ.get("GOOGLE_CLIENT_ID")
    if not audience:
        raise HTTPException(503, "Google sign-in is not configured")
    try:
        from google.oauth2 import id_token
        from google.auth.transport import requests as google_requests
        identity = id_token.verify_oauth2_token(raw_token, google_requests.Request(), audience=audience)
        if identity.get("email_verified") is not True or not identity.get("email"):
            raise ValueError()
        return identity
    except Exception:
        raise HTTPException(401, "Google sign-in could not be verified")


@router.post("/google", response_model=TokenResponse)
def google_sign_in(body: GoogleAuthRequest, db: Session = Depends(get_db)):
    identity = verified_google_identity(body.id_token)
    google_email = identity["email"]
    google_name = identity.get("name")
    google_picture = identity.get("picture")

    normalized_email = google_email.strip().lower()
    user = db.query(UserModel).filter(UserModel.email == normalized_email).first()

    if not user:
        # Check referral code
        referrer_id = None
        if body.referral_code:
            ref_code = body.referral_code.strip().upper()
            referrer = db.query(UserModel).filter(UserModel.referral_code == ref_code).first()
            if referrer:
                referrer_id = referrer.id

        base_username = normalized_email.split("@")[0]
        unique_username = base_username
        counter = 1
        while db.query(UserModel).filter(UserModel.username == unique_username).first():
            unique_username = f"{base_username}{counter}"
            counter += 1

        # Create new Google-authenticated user
        user = UserModel(
            email=normalized_email,
            username=unique_username,
            full_name=google_name or "Google Rider",
            photo_url=google_picture or "",
            referred_by=referrer_id,
            password_hash=hash_password(os.urandom(16).hex()),
        )
        db.add(user)
        db.flush()

        if referrer_id:
            db.add(ReferralModel(
                referrer_id=referrer_id,
                referred_id=user.id,
                referral_code=body.referral_code.strip().upper(),
                status="converted",
            ))

        profile = ProfileModel(
            user_id=user.id,
            avatar_url=google_picture or "",
            preferred_units="metric",
            preferred_theme="dark",
            language="en",
        )
        db.add(profile)
        db.commit()
        db.refresh(user)

    token = create_access_token(subject=user.id)
    return TokenResponse(
        access_token=token,
        token_type="bearer",
        user=UserResponse.model_validate(user),
    )


_otp_lock = Lock()


def deliver_challenge(phone, code):
    conn = os.getenv("AZURE_COMMUNICATION_CONNECTION_STRING")
    sender = os.getenv("AZURE_COMMUNICATION_FROM_NUMBER")
    if not conn or not sender:
        raise HTTPException(503, "SMS verification is not configured")
    try:
        from azure.communication.sms import SmsClient
        response = SmsClient.from_connection_string(conn).send(
            from_=sender, to=[phone], message=f"RiderMate verification code {code}. Valid for 5 minutes.")
        if not response or not response[0].successful:
            raise ValueError()
    except Exception:
        raise HTTPException(502, "SMS submission failed")


@router.post("/phone/send-otp")
def send_phone_otp(body: PhoneSendOtpRequest):
    phone = normalize_phone(body.phone)
    if not phone.startswith("+") or not phone[1:].isdigit() or not 9 <= len(phone) <= 16:
        raise HTTPException(400, "Use international format")
    now = time.time()
    code = str(100000 + secrets.randbelow(900000))
    with _otp_lock:
        for key in [k for k, v in _OTP_STORE.items() if v["expires"] <= now]:
            del _OTP_STORE[key]
        if _OTP_STORE.get(phone, {}).get("expires", 0) > now + 240:
            raise HTTPException(429, "Please wait before requesting another code")
        _OTP_STORE[phone] = {"expires": now + 300, "tries": 5, "otp": None}
    try:
        deliver_challenge(phone, code)
    except Exception:
        with _otp_lock:
            _OTP_STORE.pop(phone, None)
        raise
    with _otp_lock:
        _OTP_STORE[phone]["otp"] = code
    return {"status": "success", "message": "Verification request submitted", "expires_in_seconds": 300}


@router.post("/phone/verify-otp", response_model=UserResponse)
def verify_phone_otp(
    body: PhoneVerifyOtpRequest,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Verify OTP and attach verified phone number and SHA-256 hash to authenticated rider profile."""
    norm_phone = normalize_phone(body.phone)
    with _otp_lock:
        record = _OTP_STORE.get(norm_phone)
        is_valid = bool(record and record["otp"] and record["expires"] > time.time()
                        and record["otp"] == body.otp.strip())
        if record:
            record["tries"] -= 1
            if is_valid or record["tries"] < 1:
                _OTP_STORE.pop(norm_phone, None)

    if not is_valid:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired verification code",
        )

    current_user.phone = norm_phone
    current_user.phone_hash = hash_phone(norm_phone)
    db.commit()
    db.refresh(current_user)

    return UserResponse.model_validate(current_user)


@router.get("/me", response_model=UserResponse)
def get_me(current_user: UserModel = Depends(get_current_user)):
    """Return currently authenticated rider identity."""
    return UserResponse.model_validate(current_user)


@router.delete("/me")
def delete_me(
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Permanently delete the authenticated rider's account and cascading profile data."""
    uid = current_user.id
    # Clear self-referential referred_by links before deleting user row.
    db.query(UserModel).filter(UserModel.referred_by == uid).update({"referred_by": None})
    db.delete(current_user)
    db.commit()
    return {"status": "deleted", "user_id": uid}

