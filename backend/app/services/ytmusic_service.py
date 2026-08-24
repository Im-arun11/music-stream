"""
Service layer that wraps ytmusicapi and converts raw YouTube Music
responses into our own stable Pydantic models.

This keeps all YouTube-Music-specific parsing logic in one place,
so the rest of the backend only works with our clean models.
"""

import logging
from typing import Optional
from ytmusicapi import YTMusic

from ..models.song import Song
from ..models.artist import Artist
from ..models.album import Album
from ..models.search_response import SearchResponse

logger = logging.getLogger(__name__)


class YTMusicService:
    """Wraps ytmusicapi to provide clean, typed search results."""

    def __init__(self):
        # Initialize without auth — public/anonymous access only
        self._ytmusic = YTMusic()
        logger.info("YTMusic service initialized (anonymous mode)")

    # ──────────────────────────────────────────────
    # Public API
    # ──────────────────────────────────────────────

    def search(self, query: str, limit: int = 20) -> SearchResponse:
        """
        Search YouTube Music and return results mapped to our models.

        Args:
            query: The search string (e.g. "Anirudh Ravichander")
            limit: Max results per category

        Returns:
            SearchResponse with songs, artists, and albums lists.
        """
        if not query or not query.strip():
            return SearchResponse(query=query)

        songs: list[Song] = []
        artists: list[Artist] = []
        albums: list[Album] = []

        # Search for songs
        try:
            raw_songs = self._ytmusic.search(query, filter="songs", limit=limit)
            songs = [
                self._parse_song(item)
                for item in raw_songs
                if item.get("resultType") == "song"
            ]
        except Exception as e:
            logger.warning(f"Song search failed for '{query}': {e}")

        # Search for artists
        try:
            raw_artists = self._ytmusic.search(query, filter="artists", limit=limit)
            artists = [
                self._parse_artist(item)
                for item in raw_artists
                if item.get("resultType") == "artist"
            ]
        except Exception as e:
            logger.warning(f"Artist search failed for '{query}': {e}")

        # Search for albums
        try:
            raw_albums = self._ytmusic.search(query, filter="albums", limit=limit)
            albums = [
                self._parse_album(item)
                for item in raw_albums
                if item.get("resultType") == "album"
            ]
        except Exception as e:
            logger.warning(f"Album search failed for '{query}': {e}")

        return SearchResponse(
            query=query,
            songs=songs,
            artists=artists,
            albums=albums,
        )

    # ──────────────────────────────────────────────
    # Private parsers — raw ytmusicapi dict → our model
    # ──────────────────────────────────────────────

    def _parse_song(self, raw: dict) -> Song:
        """Convert a raw ytmusicapi song dict into our Song model."""
        # Extract primary artist
        artists_list = raw.get("artists") or []
        artist_name = artists_list[0].get("name", "Unknown") if artists_list else "Unknown"
        artist_id = artists_list[0].get("id") if artists_list else None

        # Extract album info
        album_info = raw.get("album") or {}
        album_name = album_info.get("name")
        album_id = album_info.get("id")

        # Extract best thumbnail (last = largest)
        artwork_url = self._get_best_thumbnail(raw.get("thumbnails"))

        # Duration — ytmusicapi gives "duration" as a string like "3:45"
        duration = raw.get("duration")

        return Song(
            id=raw.get("videoId", ""),
            title=raw.get("title", "Unknown"),
            artist_name=artist_name,
            artist_id=artist_id,
            album_name=album_name,
            album_id=album_id,
            artwork_url=artwork_url,
            duration=duration,
            video_id=raw.get("videoId"),
            source="youtube_music",
        )

    def _parse_artist(self, raw: dict) -> Artist:
        """Convert a raw ytmusicapi artist dict into our Artist model."""
        artwork_url = self._get_best_thumbnail(raw.get("thumbnails"))
        subscribers = raw.get("subscribers")

        return Artist(
            id=raw.get("browseId", ""),
            name=raw.get("artist", raw.get("title", "Unknown")),
            thumbnail_url=artwork_url,
            subscribers=subscribers,
            source="youtube_music",
        )

    def _parse_album(self, raw: dict) -> Album:
        """Convert a raw ytmusicapi album dict into our Album model."""
        artists_list = raw.get("artists") or []
        artist_name = artists_list[0].get("name", "Unknown") if artists_list else "Unknown"
        artwork_url = self._get_best_thumbnail(raw.get("thumbnails"))

        return Album(
            id=raw.get("browseId", ""),
            title=raw.get("title", "Unknown"),
            artist_name=artist_name,
            artwork_url=artwork_url,
            year=raw.get("year"),
            source="youtube_music",
        )

    @staticmethod
    def _get_best_thumbnail(thumbnails: Optional[list]) -> Optional[str]:
        """Pick the highest-resolution thumbnail URL from a list."""
        if not thumbnails:
            return None
        # ytmusicapi returns thumbnails sorted small→large; take last
        return thumbnails[-1].get("url")


# Singleton instance — reuse the same YTMusic connection
_service_instance: Optional[YTMusicService] = None


def get_ytmusic_service() -> YTMusicService:
    """Get or create the singleton YTMusicService instance."""
    global _service_instance
    if _service_instance is None:
        _service_instance = YTMusicService()
    return _service_instance
