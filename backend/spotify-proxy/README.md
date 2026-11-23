# Dunda Spotify OAuth & Client-Credentials Proxy

This proxy powers `/spotify/*` endpoints for Dunda on either **Cloudflare Workers** or **Node.js (v18+)**.

## Environment Secrets
Set these in Cloudflare Worker secrets or local Node environment variables:
- `SPOTIFY_CLIENT_ID`
- `SPOTIFY_CLIENT_SECRET`
- `SPOTIFY_REDIRECT_URI` (e.g. `https://<your-worker>.workers.dev/spotify/auth/callback`)

## Run Locally with Node
```bash
SPOTIFY_CLIENT_ID=your_id SPOTIFY_CLIENT_SECRET=your_secret node backend/spotify-proxy/node-server.mjs
```
Then run Flutter pointing at the local proxy:
```bash
flutter run --dart-define=SPOTIFY_PROXY_URL=http://127.0.0.1:8787
```

## Deploy to Cloudflare Workers
```bash
cd backend/spotify-proxy
npx wrangler secret put SPOTIFY_CLIENT_ID
npx wrangler secret put SPOTIFY_CLIENT_SECRET
npx wrangler deploy
```

## Endpoints
- `GET /spotify/health` — Readiness & credential status
- `GET /spotify/auth/login` — Redirects (or `?mode=json`) to Spotify OAuth authorize screen (`user-top-read user-read-email`)
- `GET /spotify/auth/callback?code=...` — Exchanges auth code for `accessToken` + `refreshToken`
- `POST /spotify/auth/refresh` — Refreshes a user `accessToken`
- `GET /spotify/top-tracks?time_range=long_term&limit=10` — Reads personalized user top tracks when `Authorization: Bearer <token>` is supplied, or falls back to curated Zambian/Afrobeats tracks via Client Credentials
- `GET /spotify/search?q=...&limit=12` — Searches Spotify tracks using cached Client Credentials token
- `GET /spotify/featured?limit=12` — Fetches trending Afro-Pop / Zed Beats tracks for Dunda
