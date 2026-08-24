"""
Search route — GET /api/search?q=...

This is the first real backend feature. It receives a query from
the Flutter app, calls ytmusicapi via our service layer, and returns
a clean JSON response.
"""

import logging
from fastapi import APIRouter, Query, HTTPException

from ..models.search_response import SearchResponse
from ..services.ytmusic_service import get_ytmusic_service

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api", tags=["search"])


@router.get("/search", response_model=SearchResponse)
async def search_music(
    q: str = Query(
        ...,
        min_length=1,
        max_length=200,
        description="Search query (e.g. 'Anirudh Ravichander')",
    ),
    limit: int = Query(
        default=20,
        ge=1,
        le=50,
        description="Max results per category",
    ),
) -> SearchResponse:
    """
    Search YouTube Music for songs, artists, and albums.

    Returns a unified response with all three result types.
    """
    try:
        service = get_ytmusic_service()
        results = service.search(query=q.strip(), limit=limit)
        return results

    except Exception as e:
        logger.error(f"Search failed for query '{q}': {e}", exc_info=True)
        raise HTTPException(
            status_code=502,
            detail=f"Failed to fetch search results from YouTube Music: {str(e)}",
        )
