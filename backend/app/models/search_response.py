from pydantic import BaseModel
from typing import List
from .song import Song
from .artist import Artist
from .album import Album


class SearchResponse(BaseModel):
    """The unified search response returned to Flutter."""

    query: str
    songs: List[Song] = []
    artists: List[Artist] = []
    albums: List[Album] = []
