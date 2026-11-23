import assert from 'node:assert/strict';
import test from 'node:test';
import { handleSpotifyProxyRequest, resetTokenCache } from './worker.mjs';

const ENV = {
  SPOTIFY_CLIENT_ID: 'demo_client_id',
  SPOTIFY_CLIENT_SECRET: 'demo_client_secret',
  SPOTIFY_REDIRECT_URI: 'https://example.workers.dev/spotify/auth/callback',
};

const SAMPLE_SPOTIFY_ITEM = {
  id: '7ouMYWpwJ422jRcDASZB7P',
  name: 'Aweah Acoustic',
  duration_ms: 215000,
  popularity: 82,
  preview_url: 'https://p.scdn.co/mp3-preview/sample',
  uri: 'spotify:track:7ouMYWpwJ422jRcDASZB7P',
  external_urls: { spotify: 'https://open.spotify.com/track/7ouMYWpwJ422jRcDASZB7P' },
  artists: [{ name: 'Yo Maps' }, { name: 'Abel Chungu' }],
  album: {
    name: 'My Hero',
    images: [{ url: 'https://i.scdn.co/image/cover640', width: 640 }],
  },
};

test('CORS OPTIONS preflight returns 204', async () => {
  const res = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/search', {
      method: 'OPTIONS',
    }),
    ENV,
  );
  assert.equal(res.status, 204);
  assert.equal(res.headers.get('Access-Control-Allow-Origin'), '*');
});

test('Client Credentials token is fetched once, cached, and normalizes search tracks', async () => {
  resetTokenCache();
  let tokenCalls = 0;
  let searchCalls = 0;

  const mockFetch = async (url, init) => {
    if (String(url).includes('/api/token')) {
      tokenCalls++;
      assert.equal(init.method, 'POST');
      return new Response(
        JSON.stringify({ access_token: 'app_tok_123', expires_in: 3600 }),
        { status: 200 },
      );
    }
    if (String(url).includes('/v1/search')) {
      searchCalls++;
      assert.equal(init.headers.Authorization, 'Bearer app_tok_123');
      return new Response(
        JSON.stringify({ tracks: { items: [SAMPLE_SPOTIFY_ITEM] } }),
        { status: 200 },
      );
    }
    throw new Error(`Unexpected fetch URL: ${url}`);
  };

  const res1 = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/search?q=yo+maps&limit=5'),
    ENV,
    { fetchImpl: mockFetch },
  );
  assert.equal(res1.status, 200);
  const body1 = await res1.json();
  assert.equal(body1.tracks.length, 1);
  assert.equal(body1.tracks[0].id, 'sp_7ouMYWpwJ422jRcDASZB7P');
  assert.equal(body1.tracks[0].title, 'Aweah Acoustic');
  assert.equal(body1.tracks[0].artist, 'Yo Maps, Abel Chungu');
  assert.equal(body1.tracks[0].durationSeconds, 215);
  assert.equal(body1.tracks[0].artworkUrl, 'https://i.scdn.co/image/cover640');

  const res2 = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/featured?limit=3'),
    ENV,
    { fetchImpl: mockFetch },
  );
  assert.equal(res2.status, 200);
  assert.equal(tokenCalls, 1);
  assert.equal(searchCalls, 2);
});

test('/spotify/top-tracks forwards user OAuth Bearer token and returns normalized items', async () => {
  const mockFetch = async (url, init) => {
    assert.match(String(url), /\/v1\/me\/top\/tracks\?time_range=long_term&limit=5/);
    assert.equal(init.method, 'GET');
    assert.equal(init.body, undefined);
    assert.equal(init.headers.Authorization, 'Bearer user_oauth_token_xyz');
    return new Response(
      JSON.stringify({ items: [SAMPLE_SPOTIFY_ITEM] }),
      { status: 200 },
    );
  };

  const res = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/top-tracks?time_range=long_term&limit=5', {
      headers: { Authorization: 'Bearer user_oauth_token_xyz' },
    }),
    ENV,
    { fetchImpl: mockFetch },
  );
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.source, 'spotify_user_top_tracks');
  assert.equal(body.tracks[0].shortMiniPlayerTitle, 'Yo Maps - Aweah Acoustic');
});

test('OAuth login JSON & code exchange work cleanly', async () => {
  const loginRes = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/auth/login?mode=json&state=st1'),
    ENV,
  );
  assert.equal(loginRes.status, 200);
  const loginJson = await loginRes.json();
  assert.match(loginJson.authorizeUrl, /client_id=demo_client_id/);
  assert.match(loginJson.authorizeUrl, /scope=user-top-read/);

  const callbackRes = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/auth/callback?code=auth_code_1'),
    ENV,
    {
      fetchImpl: async () =>
        new Response(
          JSON.stringify({
            access_token: 'user_tok_999',
            refresh_token: 'ref_tok_999',
            expires_in: 3600,
          }),
          { status: 200 },
        ),
    },
  );
  assert.equal(callbackRes.status, 200);
  const cbJson = await callbackRes.json();
  assert.equal(cbJson.accessToken, 'user_tok_999');
  assert.equal(cbJson.refreshToken, 'ref_tok_999');
});

test('Returns 503 when Spotify credentials are missing', async () => {
  resetTokenCache();
  const res = await handleSpotifyProxyRequest(
    new Request('https://example.workers.dev/spotify/search?q=lusaka'),
    {},
  );
  assert.equal(res.status, 503);
  const body = await res.json();
  assert.match(body.error, /SPOTIFY_CLIENT_ID/);
});
