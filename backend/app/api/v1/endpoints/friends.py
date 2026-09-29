from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session
from typing import List, Optional

from app.db.session import get_db
from app.models.models import UserModel, FriendshipModel, FriendRequestModel, BlockedUserModel
from app.core.deps import get_current_user

router = APIRouter()


class FriendRequestPayload(BaseModel):
    receiver_id: str


@router.post("/request", status_code=status.HTTP_201_CREATED)
def send_friend_request(
    body: FriendRequestPayload,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Send a friend request to another rider."""
    if body.receiver_id == current_user.id:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot send friend request to yourself")

    receiver = db.query(UserModel).filter(UserModel.id == body.receiver_id).first()
    if not receiver:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Rider not found")

    # Check if blocked
    is_blocked = db.query(BlockedUserModel).filter(
        ((BlockedUserModel.user_id == current_user.id) & (BlockedUserModel.blocked_user_id == body.receiver_id)) |
        ((BlockedUserModel.user_id == body.receiver_id) & (BlockedUserModel.blocked_user_id == current_user.id))
    ).first()
    if is_blocked:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot interact with blocked user")

    # Check if already friends
    existing_friend = db.query(FriendshipModel).filter(
        FriendshipModel.user_id == current_user.id,
        FriendshipModel.friend_id == body.receiver_id,
    ).first()
    if existing_friend:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Already friends with this rider")

    # Check existing pending request
    existing_req = db.query(FriendRequestModel).filter(
        FriendRequestModel.sender_id == current_user.id,
        FriendRequestModel.receiver_id == body.receiver_id,
        FriendRequestModel.status == "pending",
    ).first()
    if existing_req:
        return {"message": "Friend request already sent", "request_id": existing_req.id}

    req = FriendRequestModel(sender_id=current_user.id, receiver_id=body.receiver_id, status="pending")
    db.add(req)
    db.commit()
    db.refresh(req)
    return {"message": "Friend request sent successfully", "request_id": req.id}


@router.post("/{request_id}/accept")
def accept_friend_request(
    request_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Accept incoming friend request and establish friendship."""
    req = db.query(FriendRequestModel).filter(
        FriendRequestModel.id == request_id,
        FriendRequestModel.receiver_id == current_user.id,
        FriendRequestModel.status == "pending",
    ).first()
    if not req:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Pending friend request not found")

    req.status = "accepted"

    # Create bidirectional friendship
    f1 = FriendshipModel(user_id=req.sender_id, friend_id=req.receiver_id)
    f2 = FriendshipModel(user_id=req.receiver_id, friend_id=req.sender_id)
    db.add_all([f1, f2])
    db.commit()

    return {"message": "Friend request accepted"}


@router.post("/{request_id}/reject")
def reject_friend_request(
    request_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Reject incoming friend request."""
    req = db.query(FriendRequestModel).filter(
        FriendRequestModel.id == request_id,
        FriendRequestModel.receiver_id == current_user.id,
    ).first()
    if not req:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Friend request not found")

    req.status = "rejected"
    db.commit()
    return {"message": "Friend request rejected"}


@router.get("/")
def get_friends(
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Fetch friends and pending incoming friend requests for the authenticated user."""
    friendships = db.query(FriendshipModel).filter(FriendshipModel.user_id == current_user.id).all()
    friend_ids = [f.friend_id for f in friendships]

    friends = db.query(UserModel).filter(UserModel.id.in_(friend_ids)).all() if friend_ids else []

    incoming_requests = db.query(FriendRequestModel).filter(
        FriendRequestModel.receiver_id == current_user.id,
        FriendRequestModel.status == "pending",
    ).all()

    requests_data = []
    for r in incoming_requests:
        sender = db.query(UserModel).filter(UserModel.id == r.sender_id).first()
        if sender:
            requests_data.append({
                "request_id": r.id,
                "sender_id": sender.id,
                "sender_name": sender.full_name,
                "sender_avatar": sender.photo_url,
                "created_at": r.created_at,
            })

    return {
        "friends": [
            {
                "id": f.id,
                "username": f.username,
                "full_name": f.full_name,
                "photo_url": f.photo_url,
                "rider_level": f.rider_level,
                "distance_km": f.distance_km,
            }
            for f in friends
        ],
        "incoming_requests": requests_data,
    }


@router.post("/block/{user_id}")
def block_user(
    user_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Block a rider."""
    existing = db.query(BlockedUserModel).filter(
        BlockedUserModel.user_id == current_user.id,
        BlockedUserModel.blocked_user_id == user_id,
    ).first()
    if not existing:
        block = BlockedUserModel(user_id=current_user.id, blocked_user_id=user_id)
        db.add(block)

        # Remove any existing friendships
        db.query(FriendshipModel).filter(
            ((FriendshipModel.user_id == current_user.id) & (FriendshipModel.friend_id == user_id)) |
            ((FriendshipModel.user_id == user_id) & (FriendshipModel.friend_id == current_user.id))
        ).delete(synchronize_session=False)

        db.commit()
    return {"message": "User blocked"}


@router.delete("/block/{user_id}")
def unblock_user(
    user_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Unblock a rider."""
    db.query(BlockedUserModel).filter(
        BlockedUserModel.user_id == current_user.id,
        BlockedUserModel.blocked_user_id == user_id,
    ).delete()
    db.commit()
    return {"message": "User unblocked"}


@router.delete("/request/{request_id}")
def cancel_friend_request(
    request_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Cancel a pending outgoing friend request."""
    req = db.query(FriendRequestModel).filter(
        FriendRequestModel.id == request_id,
        FriendRequestModel.sender_id == current_user.id,
        FriendRequestModel.status == "pending",
    ).first()
    if not req:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Pending request not found")
    db.delete(req)
    db.commit()
    return {"message": "Friend request cancelled"}


@router.delete("/{friend_id}")
def remove_friend(
    friend_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Remove a friend (delete bidirectional friendship)."""
    db.query(FriendshipModel).filter(
        ((FriendshipModel.user_id == current_user.id) & (FriendshipModel.friend_id == friend_id)) |
        ((FriendshipModel.user_id == friend_id) & (FriendshipModel.friend_id == current_user.id))
    ).delete(synchronize_session=False)
    db.commit()
    return {"message": "Friend removed"}


@router.post("/follow/{user_id}")
def follow_user(
    user_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Follow a user."""
    if user_id == current_user.id:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot follow yourself")

    is_blocked = db.query(BlockedUserModel).filter(
        ((BlockedUserModel.user_id == current_user.id) & (BlockedUserModel.blocked_user_id == user_id)) |
        ((BlockedUserModel.user_id == user_id) & (BlockedUserModel.blocked_user_id == current_user.id))
    ).first()
    if is_blocked:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot follow blocked user")

    existing = db.query(FriendshipModel).filter(
        FriendshipModel.user_id == current_user.id,
        FriendshipModel.friend_id == user_id,
    ).first()
    if not existing:
        follow = FriendshipModel(user_id=current_user.id, friend_id=user_id, status="accepted")
        db.add(follow)
        db.commit()
    return {"message": "Successfully followed user"}


@router.delete("/follow/{user_id}")
def unfollow_user(
    user_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Unfollow a user."""
    db.query(FriendshipModel).filter(
        FriendshipModel.user_id == current_user.id,
        FriendshipModel.friend_id == user_id,
    ).delete(synchronize_session=False)
    db.commit()
    return {"message": "Successfully unfollowed user"}


@router.get("/relationship/{user_id}")
def get_relationship_status(
    user_id: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get the relationship status between authenticated user and target user."""
    if user_id == current_user.id:
        return {"status": "NONE"}

    # 1. Blocked
    is_blocked = db.query(BlockedUserModel).filter(
        ((BlockedUserModel.user_id == current_user.id) & (BlockedUserModel.blocked_user_id == user_id)) |
        ((BlockedUserModel.user_id == user_id) & (BlockedUserModel.blocked_user_id == current_user.id))
    ).first()
    if is_blocked:
        return {"status": "BLOCKED"}

    # 2. Friendships (outgoing & incoming)
    outgoing = db.query(FriendshipModel).filter(
        FriendshipModel.user_id == current_user.id,
        FriendshipModel.friend_id == user_id,
    ).first()
    incoming = db.query(FriendshipModel).filter(
        FriendshipModel.user_id == user_id,
        FriendshipModel.friend_id == current_user.id,
    ).first()

    if outgoing and incoming:
        return {"status": "MUTUAL"}
    if outgoing:
        return {"status": "FOLLOWING"}
    if incoming:
        return {"status": "FOLLOWED_BY"}

    # 3. Friend requests
    sent_req = db.query(FriendRequestModel).filter(
        FriendRequestModel.sender_id == current_user.id,
        FriendRequestModel.receiver_id == user_id,
        FriendRequestModel.status == "pending",
    ).first()
    if sent_req:
        return {"status": "REQUEST_SENT", "request_id": sent_req.id}

    recv_req = db.query(FriendRequestModel).filter(
        FriendRequestModel.sender_id == user_id,
        FriendRequestModel.receiver_id == current_user.id,
        FriendRequestModel.status == "pending",
    ).first()
    if recv_req:
        return {"status": "REQUEST_RECEIVED", "request_id": recv_req.id}

    return {"status": "NONE"}


@router.get("/sent-requests")
def get_sent_requests(
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get pending sent friend requests."""
    sent = db.query(FriendRequestModel).filter(
        FriendRequestModel.sender_id == current_user.id,
        FriendRequestModel.status == "pending",
    ).all()
    out = []
    for r in sent:
        receiver = db.query(UserModel).filter(UserModel.id == r.receiver_id).first()
        out.append({
            "id": r.id,
            "receiver_id": r.receiver_id,
            "receiver_name": receiver.full_name if receiver else "Rider",
            "receiver_avatar": receiver.photo_url if receiver else "",
            "created_at": r.created_at,
        })
    return out


@router.get("/blocked")
def get_blocked_users(
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """List users blocked by the authenticated user."""
    blocked = db.query(BlockedUserModel).filter(BlockedUserModel.user_id == current_user.id).all()
    out = []
    for b in blocked:
        u = db.query(UserModel).filter(UserModel.id == b.blocked_user_id).first()
        if u:
            out.append({
                "id": u.id,
                "username": u.username,
                "full_name": u.full_name,
                "photo_url": u.photo_url,
            })
    return out


@router.get("/search")
def search_users(
    q: str,
    current_user: UserModel = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Search riders by username, full name, or phone excluding self and blocked users."""
    if not q.strip():
        return []

    blocked = db.query(BlockedUserModel).filter(
        (BlockedUserModel.user_id == current_user.id) | (BlockedUserModel.blocked_user_id == current_user.id)
    ).all()
    excluded_ids = {b.user_id for b in blocked} | {b.blocked_user_id for b in blocked} | {current_user.id}

    term = f"%{q.strip()}%"
    users = db.query(UserModel).filter(
        (UserModel.username.ilike(term)) | (UserModel.full_name.ilike(term)) | (UserModel.phone.ilike(term)),
        ~UserModel.id.in_(excluded_ids)
    ).limit(20).all()

    return [
        {
            "id": u.id,
            "username": u.username,
            "full_name": u.full_name,
            "photo_url": u.photo_url,
            "rider_level": u.rider_level,
            "distance_km": u.distance_km,
        }
        for u in users
    ]
