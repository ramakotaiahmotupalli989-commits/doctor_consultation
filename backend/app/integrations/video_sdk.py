"""Video calling SDK integration stub (Agora / WebRTC).

Phase 2: Replace with actual SDK calls.
"""

from __future__ import annotations

import uuid


class VideoSDK:
    """Abstract video calling interface."""

    async def create_room(self) -> dict:
        """Create a video call room. Returns room_id and token."""
        room_id = f"room_{uuid.uuid4().hex[:12]}"
        return {
            "room_id": room_id,
            "token": f"token_{uuid.uuid4().hex}",
            "status": "created",
        }

    async def generate_token(self, room_id: str, user_id: str, role: str) -> str:
        """Generate a participant token for a room."""
        return f"participant_token_{uuid.uuid4().hex}"

    async def end_room(self, room_id: str) -> bool:
        """End/close a video room."""
        return True


video_sdk = VideoSDK()
