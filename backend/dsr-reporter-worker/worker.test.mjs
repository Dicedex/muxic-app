import assert from 'node:assert/strict';
import test from 'node:test';
import workerDefault, {
  getPreviousMonthPeriod,
  handleDsrReporterRequest,
  resetDsrInMemoryStore,
} from './worker.mjs';

test('getPreviousMonthPeriod resolves previous YYYY-MM on the 1st of the month', () => {
  assert.equal(
    getPreviousMonthPeriod(new Date('2026-11-01T00:00:00Z')),
    '2026-10',
  );
  assert.equal(
    getPreviousMonthPeriod(new Date('2027-01-01T00:00:00Z')),
    '2026-12',
  );
});

test('DSR Worker filters validated streams (>= 30s), separates reports by SenderDPID (Afromail vs RouteNote), and places TSVs in /outgoing/{dpid}/reports/', async () => {
  resetDsrInMemoryStore();

  // 1. Ingest stream events for October 2026:
  // - Afromail (PADPIDA2021051401A): 1,000 validated streams (180s) + 50 skipped sub-30s streams (12s)
  // - RouteNote (PADPIDA2010090201R): 400 validated streams (210s)
  const recordRes = await handleDsrReporterRequest(
    new Request('https://dsr.workers.dev/dsr/stream-event', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        events: [
          {
            reportingPeriod: '2026-10',
            senderDpid: 'PADPIDA2021051401A',
            distributorName: 'Afromail',
            upc: '600249812345',
            isrc: 'ZMDND2600101',
            title: 'Aweah (Lusaka VIP Mix)',
            displayArtist: 'Yo Maps feat. Chef 187',
            territory: 'ZM',
            durationSeconds: 185,
            streamCount: 1000,
          },
          {
            reportingPeriod: '2026-10',
            senderDpid: 'PADPIDA2021051401A',
            distributorName: 'Afromail',
            upc: '600249812345',
            isrc: 'ZMDND2600101',
            title: 'Aweah (Lusaka VIP Mix)',
            displayArtist: 'Yo Maps feat. Chef 187',
            territory: 'ZM',
            durationSeconds: 12, // < 30s -> must be excluded from royalties!
            streamCount: 50,
          },
          {
            reportingPeriod: '2026-10',
            senderDpid: 'PADPIDA2010090201R',
            distributorName: 'RouteNote',
            upc: '700999888777',
            isrc: 'ZMRTN2600202',
            title: 'Copperbelt Sunrise',
            displayArtist: 'Chile One',
            territory: 'ZM',
            durationSeconds: 210,
            streamCount: 400,
          },
        ],
      }),
    }),
  );

  assert.equal(recordRes.status, 201);
  const recordJson = await recordRes.json();
  assert.equal(recordJson.validatedStreamsAdded, 1400);
  assert.equal(recordJson.ignoredSub30sStreams, 50);

  // 2. Trigger the monthly cron handler on Nov 1, 2026 00:00 UTC -> generates Oct 2026 (2026-10)
  const cronResult = await workerDefault.scheduled(
    { scheduledTime: Date.parse('2026-11-01T00:00:00Z') },
    { DUNDA_RATE_PER_STREAM_ZMW: '0.0650', DUNDA_FX_ZMW_PER_USD: '26.00' },
  );

  assert.equal(cronResult.ok, true);
  assert.equal(cronResult.reportingPeriod, '2026-10');
  assert.equal(cronResult.reportsGeneratedCount, 2);

  // 3. Verify Afromail's outgoing report is isolated in /outgoing/PADPIDA2021051401A/reports/
  const afromailReport = cronResult.reports.find(
    (r) => r.senderDpid === 'PADPIDA2021051401A',
  );
  assert.ok(afromailReport);
  assert.equal(
    afromailReport.outgoingPath,
    '/outgoing/PADPIDA2021051401A/reports/DSR_DUNDA_PADPIDA2021051401A_2026-10.tsv',
  );
  assert.equal(afromailReport.totalValidatedStreams, 1000);
  assert.equal(afromailReport.totalRoyaltyZmw, 65.0); // 1000 * 0.0650 ZMW
  assert.equal(afromailReport.totalRoyaltyUsd, 2.5); // 65.0 / 26.00 USD

  // 4. Verify RouteNote's outgoing report is isolated in /outgoing/PADPIDA2010090201R/reports/
  const routeNoteReport = cronResult.reports.find(
    (r) => r.senderDpid === 'PADPIDA2010090201R',
  );
  assert.ok(routeNoteReport);
  assert.equal(
    routeNoteReport.outgoingPath,
    '/outgoing/PADPIDA2010090201R/reports/DSR_DUNDA_PADPIDA2010090201R_2026-10.tsv',
  );
  assert.equal(routeNoteReport.totalValidatedStreams, 400);
  assert.equal(routeNoteReport.totalRoyaltyZmw, 26.0); // 400 * 0.0650 ZMW
  assert.equal(routeNoteReport.totalRoyaltyUsd, 1.0); // 26.0 / 26.00 USD

  // 5. Download Afromail's TSV flat file and confirm it contains only Afromail's ISRC & tab-separated DSR rows
  const downloadRes = await handleDsrReporterRequest(
    new Request(
      'https://dsr.workers.dev/dsr/download?path=/outgoing/PADPIDA2021051401A/reports/DSR_DUNDA_PADPIDA2021051401A_2026-10.tsv',
    ),
  );
  assert.equal(downloadRes.status, 200);
  const tsvText = await downloadRes.text();
  assert.match(tsvText, /RECIPIENT_DPID=PADPIDA2021051401A/);
  assert.match(tsvText, /SR01\t2026-10\tPADPIDA2021051401A\tAfromail\t600249812345\tZMDND2600101/);
  assert.match(tsvText, /\tZM\tSubscriptionModel\tOnDemandStream\t1000\t0\.0650\t65\.0000\t26\.0000\t2\.5000\tZMW\tUSD/);
  assert.doesNotMatch(tsvText, /RouteNote/);
  assert.doesNotMatch(tsvText, /ZMRTN2600202/);
});
