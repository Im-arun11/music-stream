from pydantic import BaseModel
from typing import Optional


class Artist(BaseModel):
    """An artist from YouTube Music, mapped to our own stable schema."""

    id: str
    name: str
    thumbnail_url: Optional[str] = None
    subscribers: Optional[str] = None
    source: str = "youtube_music"

    class Config:
        populate_by_name = True
