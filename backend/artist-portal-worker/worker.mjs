/**
 * Dunda Artist Portal & Royalty Management Worker (`dunda-artist-portal`)
 *
 * Dedicated exclusively to direct independent creator studio management,
 * release scheduling, analytics overview, and Mobile Money / Bank royalty payouts.
 */

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Firebase-Uid',
};

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store',
      ...CORS_HEADERS,
    },
  });
}

export async function handleArtistPortalRequest(request) {
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '') || '/';

  if (path === '/' || path === '/artist-portal/health') {
    return jsonResponse({
      ok: true,
      service: 'dunda-artist-portal',
      endpoints: [
        '/artist-portal/health',
        '/api/artist-portal/overview',
        '/api/artist-portal/releases',
        '/api/artist-portal/payout',
      ],
    });
  }

  if ((path === '/api/artist-portal/overview' || path === '/artist-portal/overview') && request.method === 'GET') {
    const uid = request.headers.get('X-Firebase-Uid') ?? 'guest';
    return jsonResponse({
      ok: true,
      service: 'dunda-artist-portal',
      backend: 'cloudflare-workers',
      uid,
      artistName: 'Yo Maps',
      liveListenersNow: 1842,
      monthlyListeners: 684200,
      totalStreams: 14820400,
      availableBalanceZmw: 48920,
    });
  }

  if ((path === '/api/artist-portal/releases' || path === '/artist-portal/releases') && request.method === 'POST') {
    const body = await request.json().catch(() => ({}));
    const title = String(body?.title ?? '').trim();
    if (!title) {
      return jsonResponse({ error: 'Release title is required.' }, 400);
    }
    return jsonResponse(
      {
        ok: true,
        service: 'dunda-artist-portal',
        backend: 'cloudflare-workers',
        id: `rel_${Date.now()}`,
        title,
        status: body?.pitchToEditorial ? 'Scheduled' : 'In Review',
        isrcCode: `ZM-DND-26-${Math.floor(10000 + Math.random() * 89999)}`,
      },
      201,
    );
  }

  if ((path === '/api/artist-portal/payout' || path === '/artist-portal/payout') && request.method === 'POST') {
    const body = await request.json().catch(() => ({}));
    const amount = Number(body?.amountZmw ?? 0);
    const destination = String(body?.destination ?? '').trim();
    if (!destination || amount <= 0) {
      return jsonResponse({ error: 'Valid destination and amountZmw are required.' }, 400);
    }
    return jsonResponse(
      {
        ok: true,
        service: 'dunda-artist-portal',
        backend: 'cloudflare-workers',
        reference: `DND-PAY-${Math.floor(90000 + Math.random() * 9999)}`,
        method: String(body?.method ?? 'MTN MoMo'),
        destination,
        amountZmw: amount,
        status: 'Processing',
      },
      201,
    );
  }

  return jsonResponse({ error: `Not found on dunda-artist-portal: ${path}` }, 404);
}

export default {
  fetch(request) {
    return handleArtistPortalRequest(request);
  },
};
