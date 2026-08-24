from pydantic import BaseModel
from typing import Optional


class Album(BaseModel):
    """An album from YouTube Music, mapped to our own stable schema."""

    id: str
    title: str
    artist_name: Optional[str] = None
    artwork_url: Optional[str] = None
    year: Optional[str] = None
    source: str = "youtube_music"

    class Config:
        populate_by_name = True
