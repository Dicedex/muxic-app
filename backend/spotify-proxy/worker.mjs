/**
 * Dunda Spotify OAuth & Client-Credentials Proxy (Cloudflare Worker & Node)
 *
 * Endpoints:
 *   GET  /spotify/health              -> Proxy readiness status
 *   GET  /spotify/auth/login          -> Spotify OAuth Authorization URL / redirect
 *   GET  /spotify/auth/callback       -> Exchange auth code for access + refresh tokens
 *   POST /spotify/auth/refresh        -> Refresh a Spotify user access token
 *   GET  /spotify/top-tracks          -> Normalized user top tracks (or curated fallback)
 *   GET  /spotify/search?q=...        -> Normalized Spotify track search feed
 *   GET  /spotify/featured            -> Normalized trending music feed for Dunda
 */

const SPOTIFY_ACCOUNTS_BASE = 'https://accounts.spotify.com';
const SPOTIFY_API_BASE = 'https://api.spotify.com/v1';

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};

let cachedAppToken = null;
let cachedAppTokenExpiresAtMs = 0;

/** Clear cached app token (used by tests or secret rotation). */
export function resetTokenCache() {
  cachedAppToken = null;
  cachedAppTokenExpiresAtMs = 0;
}

function jsonResponse(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store',
      ...CORS_HEADERS,
      ...extraHeaders,
    },
  });
}

function normalizeSpotifyTrack(raw) {
  const track = raw?.track ?? raw ?? {};
  const id = String(track.id ?? '').trim();
  const title = String(track.name ?? 'Untitled Track').trim();
  const artists = Array.isArray(track.artists)
    ? track.artists.map((a) => String(a?.name ?? '').trim()).filter(Boolean)
    : [];
  const artist = artists.length > 0 ? artists.join(', ') : 'Spotify Artist';

  const album = track.album ?? {};
  const albumName = String(album.name ?? 'Spotify Release').trim();
  const images = Array.isArray(album.images) ? album.images : [];
  const artworkUrl =
    images.find((img) => img?.width >= 300)?.url ?? images[0]?.url ?? '';

  const durationMs = Number(track.duration_ms ?? 0);
  const durationSeconds =
    Number.isFinite(durationMs) && durationMs > 0
      ? Math.max(30, Math.round(durationMs / 1000))
      : 210;

  return {
    id: id ? `sp_${id}` : `sp_${title.toLowerCase().replace(/[^a-z0-9]+/g, '_')}`,
    title,
    shortMiniPlayerTitle: `${artist.split(',')[0].trim()} - ${title}`,
    artist,
    producerCredit: `Album: ${albumName}`,
    genreStationSubtitle: `${albumName} • Spotify`,
    artworkUrl,
    durationSeconds,
    previewUrl: track.preview_url ?? null,
    spotifyUri: track.uri ?? null,
    spotifyUrl: track.external_urls?.spotify ?? null,
    popularity: Number(track.popularity ?? 0),
  };
}

function extractBearerToken(request, url) {
  const authHeader = request.headers.get('Authorization') ?? '';
  if (authHeader.toLowerCase().startsWith('bearer ')) {
    const token = authHeader.slice(7).trim();
    if (token && token !== 'undefined' && token !== 'null') {
      return token;
    }
  }
  const queryToken = url.searchParams.get('access_token')?.trim() ?? '';
  if (queryToken && queryToken !== 'undefined' && queryToken !== 'null') {
    return queryToken;
  }
  return '';
}

function encodeBasicCredentials(clientId, clientSecret) {
  const raw = `${clientId}:${clientSecret}`;
  if (typeof btoa === 'function') {
    return btoa(raw);
  }
  return Buffer.from(raw, 'utf8').toString('base64');
}

async function getClientCredentialsToken(env, fetchImpl) {
  const now = Date.now();
  if (cachedAppToken && now < cachedAppTokenExpiresAtMs - 60_000) {
    return cachedAppToken;
  }

  const clientId = String(env?.SPOTIFY_CLIENT_ID ?? '').trim();
  const clientSecret = String(env?.SPOTIFY_CLIENT_SECRET ?? '').trim();
  if (!clientId || !clientSecret) {
    const err = new Error(
      'Missing SPOTIFY_CLIENT_ID or SPOTIFY_CLIENT_SECRET environment secrets.',
    );
    err.status = 503;
    throw err;
  }

  const res = await fetchImpl(`${SPOTIFY_ACCOUNTS_BASE}/api/token`, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${encodeBasicCredentials(clientId, clientSecret)}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({ grant_type: 'client_credentials' }).toString(),
  });

  const payload = await res.json();
  if (!res.ok || !payload?.access_token) {
    const err = new Error(
      payload?.error_description ??
        payload?.error ??
        `Spotify token request failed (${res.status})`,
    );
    err.status = res.status >= 400 ? res.status : 502;
    throw err;
  }

  const expiresInSec = Number(payload.expires_in ?? 3600);
  cachedAppToken = payload.access_token;
  cachedAppTokenExpiresAtMs = now + expiresInSec * 1000;
  return cachedAppToken;
}

async function fetchSpotifyJson(pathAndQuery, token, fetchImpl) {
  const cleanPath = pathAndQuery.startsWith('/') ? pathAndQuery : `/${pathAndQuery}`;
  const res = await fetchImpl(`${SPOTIFY_API_BASE}${cleanPath}`, {
    method: 'GET',
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/json',
    },
  });

  const payload = await res.json();
  if (!res.ok) {
    const err = new Error(
      payload?.error?.message ?? `Spotify API error (${res.status})`,
    );
    err.status = res.status;
    throw err;
  }
  return payload;
}

async function exchangeSpotifyToken(formParams, env, fetchImpl) {
  const clientId = String(env?.SPOTIFY_CLIENT_ID ?? '').trim();
  const clientSecret = String(env?.SPOTIFY_CLIENT_SECRET ?? '').trim();
  if (!clientId || !clientSecret) {
    const err = new Error(
      'Missing SPOTIFY_CLIENT_ID or SPOTIFY_CLIENT_SECRET environment secrets.',
    );
    err.status = 503;
    throw err;
  }

  const res = await fetchImpl(`${SPOTIFY_ACCOUNTS_BASE}/api/token`, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${encodeBasicCredentials(clientId, clientSecret)}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams(formParams).toString(),
  });

  const payload = await res.json();
  if (!res.ok) {
    const err = new Error(
      payload?.error_description ??
        payload?.error ??
        `Spotify OAuth token exchange failed (${res.status})`,
    );
    err.status = res.status;
    throw err;
  }
  return payload;
}

export async function handleSpotifyProxyRequest(
  request,
  env = {},
  { fetchImpl = fetch } = {},
) {
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '') || '/';

  try {
    if (path === '/spotify/health') {
      return jsonResponse({
        ok: true,
        service: 'dunda-spotify-proxy',
        clientConfigured: Boolean(
          env?.SPOTIFY_CLIENT_ID && env?.SPOTIFY_CLIENT_SECRET,
        ),
        endpoints: [
          '/spotify/health',
          '/spotify/auth/login',
          '/spotify/auth/callback',
          '/spotify/auth/refresh',
          '/spotify/top-tracks',
          '/spotify/search',
          '/spotify/featured',
        ],
      });
    }

    if (path === '/spotify/auth/login') {
      const clientId = String(env?.SPOTIFY_CLIENT_ID ?? '').trim();
      const redirectUri = String(
        url.searchParams.get('redirect_uri') ?? env?.SPOTIFY_REDIRECT_URI ?? '',
      ).trim();
      if (!clientId || !redirectUri) {
        return jsonResponse(
          {
            error:
              'Missing SPOTIFY_CLIENT_ID or redirect_uri / SPOTIFY_REDIRECT_URI.',
          },
          503,
        );
      }

      const scope =
        url.searchParams.get('scope')?.trim() ||
        'user-top-read user-read-email';
      const state = url.searchParams.get('state')?.trim() || crypto.randomUUID();
      const authParams = new URLSearchParams({
        client_id: clientId,
        response_type: 'code',
        redirect_uri: redirectUri,
        scope,
        state,
      });
      const authorizeUrl = `${SPOTIFY_ACCOUNTS_BASE}/authorize?${authParams.toString()}`;

      if (url.searchParams.get('mode') === 'json') {
        return jsonResponse({ authorizeUrl, state });
      }
      return Response.redirect(authorizeUrl, 302);
    }

    if (path === '/spotify/auth/callback') {
      const code = url.searchParams.get('code')?.trim() ?? '';
      const oauthError = url.searchParams.get('error')?.trim() ?? '';
      if (oauthError) {
        return jsonResponse({ error: oauthError }, 400);
      }
      if (!code) {
        return jsonResponse({ error: 'Missing OAuth authorization code.' }, 400);
      }

      const redirectUri = String(
        url.searchParams.get('redirect_uri') ?? env?.SPOTIFY_REDIRECT_URI ?? '',
      ).trim();
      const tokenPayload = await exchangeSpotifyToken(
        {
          grant_type: 'authorization_code',
          code,
          redirect_uri: redirectUri,
        },
        env,
        fetchImpl,
      );

      return jsonResponse({
        accessToken: tokenPayload.access_token,
        refreshToken: tokenPayload.refresh_token ?? null,
        expiresIn: tokenPayload.expires_in ?? 3600,
        tokenType: tokenPayload.token_type ?? 'Bearer',
        scope: tokenPayload.scope ?? '',
      });
    }

    if (path === '/spotify/auth/refresh' && request.method === 'POST') {
      const body = await request.json().catch(() => ({}));
      const refreshToken = String(body?.refresh_token ?? body?.refreshToken ?? '').trim();
      if (!refreshToken) {
        return jsonResponse({ error: 'Missing refresh_token.' }, 400);
      }

      const tokenPayload = await exchangeSpotifyToken(
        {
          grant_type: 'refresh_token',
          refresh_token: refreshToken,
        },
        env,
        fetchImpl,
      );
      return jsonResponse({
        accessToken: tokenPayload.access_token,
        refreshToken: tokenPayload.refresh_token ?? refreshToken,
        expiresIn: tokenPayload.expires_in ?? 3600,
        tokenType: tokenPayload.token_type ?? 'Bearer',
      });
    }

    if (path === '/spotify/top-tracks') {
      const timeRange = url.searchParams.get('time_range') || 'long_term';
      const limit = Math.min(50, Math.max(1, Number(url.searchParams.get('limit') || 10)));
      const userToken = extractBearerToken(request, url);
      const requireUserAuth = url.searchParams.get('require_user_auth') === 'true';

      if (userToken) {
        const spotifyData = await fetchSpotifyJson(
          `/me/top/tracks?time_range=${encodeURIComponent(timeRange)}&limit=${limit}`,
          userToken,
          fetchImpl,
        );
        const tracks = Array.isArray(spotifyData?.items)
          ? spotifyData.items.map(normalizeSpotifyTrack)
          : [];
        return jsonResponse({
          source: 'spotify_user_top_tracks',
          timeRange,
          count: tracks.length,
          tracks,
        });
      }

      if (requireUserAuth) {
        return jsonResponse(
          {
            error:
              'Spotify OAuth Bearer token required for personalized top tracks.',
          },
          401,
        );
      }

      const appToken = await getClientCredentialsToken(env, fetchImpl);
      const market = url.searchParams.get('market') || 'ZM';
      const fallbackData = await fetchSpotifyJson(
        `/search?q=${encodeURIComponent('afrobeats zambia')}&type=track&market=${encodeURIComponent(market)}&limit=${limit}`,
        appToken,
        fetchImpl,
      );
      const items = fallbackData?.tracks?.items ?? [];
      const tracks = items.map(normalizeSpotifyTrack);
      return jsonResponse({
        source: 'spotify_client_credentials_fallback',
        market,
        count: tracks.length,
        tracks,
      });
    }

    if (path === '/spotify/search' || path === '/spotify/featured') {
      const limit = Math.min(50, Math.max(1, Number(url.searchParams.get('limit') || 12)));
      const market = url.searchParams.get('market') || 'ZM';
      const query =
        path === '/spotify/featured'
          ? url.searchParams.get('q')?.trim() || 'afropop zed beats'
          : url.searchParams.get('q')?.trim() || '';

      if (!query) {
        return jsonResponse({ error: 'Missing required query parameter ?q=' }, 400);
      }

      const appToken = await getClientCredentialsToken(env, fetchImpl);
      const spotifyData = await fetchSpotifyJson(
        `/search?q=${encodeURIComponent(query)}&type=track&market=${encodeURIComponent(market)}&limit=${limit}`,
        appToken,
        fetchImpl,
      );
      const items = spotifyData?.tracks?.items ?? [];
      const tracks = items.map(normalizeSpotifyTrack);
      return jsonResponse({
        source: path === '/spotify/featured' ? 'spotify_featured' : 'spotify_search',
        query,
        market,
        count: tracks.length,
        tracks,
      });
    }

    return jsonResponse({ error: `Not found: ${path}` }, 404);
  } catch (err) {
    const status = Number(err?.status ?? 500);
    return jsonResponse(
      { error: err?.message ?? 'Internal Spotify proxy error' },
      status >= 400 && status < 600 ? status : 500,
    );
  }
}

export default {
  fetch(request, env) {
    return handleSpotifyProxyRequest(request, env);
  },
};
