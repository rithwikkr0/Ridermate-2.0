"""Add verified recipient consent and idempotent provider attempts."""
from alembic import op
from app.api.v1.endpoints.whatsapp import Consent, Attempt

revision = "0003"
down_revision = "0002"


def upgrade():
    for model in (Consent, Attempt):
        model.__table__.create(op.get_bind(), checkfirst=True)


def downgrade():
    for model in (Attempt, Consent):
        model.__table__.drop(op.get_bind(), checkfirst=True)
