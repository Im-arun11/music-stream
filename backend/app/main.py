"""
Measure Backend — FastAPI application entry point.

Provides the API layer between the Flutter app and YouTube Music
via ytmusicapi. Only search is implemented for now.
"""

import logging
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .routes.search import router as search_router

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s  %(message)s",
)

app = FastAPI(
    title="Measure Backend",
    description="Backend API for the Measure music app",
    version="0.1.0",
)

# ── CORS ──
# Allow Flutter (any origin during dev) to make requests.
# Tighten this in production.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routes ──
app.include_router(search_router)


@app.get("/api/health")
async def health_check():
    """Simple health check endpoint."""
    return {"status": "ok", "service": "measure-backend"}
