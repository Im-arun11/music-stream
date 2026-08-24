from pydantic import BaseModel
from typing import Optional


class Song(BaseModel):
    """A song from YouTube Music, mapped to our own stable schema."""

    id: str
    title: str
    artist_name: str
    artist_id: Optional[str] = None
    album_name: Optional[str] = None
    album_id: Optional[str] = None
    artwork_url: Optional[str] = None
    duration: Optional[str] = None
    video_id: Optional[str] = None
    source: str = "youtube_music"

    class Config:
        # Allow camelCase aliases for JSON serialization to Flutter
        populate_by_name = True
