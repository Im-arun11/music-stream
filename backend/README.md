# Measure Backend

The backend API for the Measure music app, powered by FastAPI and ytmusicapi.

## Prerequisites

- Python 3.10+

## Setup

```bash
cd backend

# Create virtual environment (recommended)
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

## Running the Server

```bash
# From the backend/ directory
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The server will start at `http://0.0.0.0:8000`.

- API docs: http://localhost:8000/docs
- Health check: http://localhost:8000/api/health

## API Endpoints

### `GET /api/health`

Health check.

### `GET /api/search?q={query}`

Search YouTube Music for songs, artists, and albums.

**Parameters:**
- `q` (required): Search query string (1–200 characters)
- `limit` (optional, default 20): Max results per category (1–50)

**Example:**
```
GET /api/search?q=Anirudh+Ravichander
```

**Response:**
```json
{
  "query": "Anirudh Ravichander",
  "songs": [
    {
      "id": "...",
      "title": "...",
      "artist_name": "...",
      "artist_id": "...",
      "album_name": "...",
      "album_id": "...",
      "artwork_url": "...",
      "duration": "3:45",
      "video_id": "...",
      "source": "youtube_music"
    }
  ],
  "artists": [...],
  "albums": [...]
}
```

## For Physical Device Testing

When testing with a Flutter app on a physical Android device:

1. Find your computer's local IP:
   ```bash
   # Windows
   ipconfig
   # Look for "IPv4 Address" under your Wi-Fi adapter
   ```

2. Make sure your phone and computer are on the same Wi-Fi network.

3. The server binds to `0.0.0.0` by default, so it accepts connections from any device on the network.

4. Update the Flutter app's API config to point to your computer's IP (e.g., `http://192.168.1.100:8000`).
