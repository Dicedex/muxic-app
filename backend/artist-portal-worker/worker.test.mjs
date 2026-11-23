import assert from 'node:assert/strict';
import test from 'node:test';
import { handleArtistPortalRequest } from './worker.mjs';

test('Dedicated Artist Portal Worker handles overview, release upload, and payout', async () => {
  const overviewRes = await handleArtistPortalRequest(
    new Request('https://artist.workers.dev/api/artist-portal/overview', {
      headers: { 'X-Firebase-Uid': 'uid_abc_123' },
    }),
  );
  assert.equal(overviewRes.status, 200);
  const overview = await overviewRes.json();
  assert.equal(overview.service, 'dunda-artist-portal');
  assert.equal(overview.uid, 'uid_abc_123');

  const releaseRes = await handleArtistPortalRequest(
    new Request('https://artist.workers.dev/api/artist-portal/releases', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ title: 'Lusaka Nights', pitchToEditorial: true }),
    }),
  );
  assert.equal(releaseRes.status, 201);

  const payoutRes = await handleArtistPortalRequest(
    new Request('https://artist.workers.dev/api/artist-portal/payout', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        method: 'MTN MoMo',
        destination: '+260 966537340',
        amountZmw: 5000,
      }),
    }),
  );
  assert.equal(payoutRes.status, 201);
});
