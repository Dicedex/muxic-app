/**
 * Dunda Monthly Digital Sales Report (DSR) Generator Worker (`dunda-dsr-reporter`)
 *
 * Dedicated exclusively to:
 * 1. Recording and validating stream telemetry (counting only streams >= 30 seconds).
 * 2. Grouping monthly usage by `SenderDPID` (e.g., Afromail, RouteNote, DistroKid,
 *    TuneCore, Believe, ONErpm, CD Baby), `ISRC`, `UPC`, and `Territory` (`ZM`).
 * 3. Computing royalties owed in both `ZMW` and `USD`.
 * 4. Formatting standardized DDEX DSR flat files (TSV / CSV) with `HEAD`, `SY01`,
 *    `SR01` usage lines, and `FOOT` checksum rows.
 * 5. Automatically running on the 1st of every month via Cloudflare Cron (`0 0 1 * *`)
 *    and placing each distributor's report into:
 *      `/outgoing/{distributor_dpid}/reports/DSR_DUNDA_{distributor_dpid}_{YYYY-MM}.tsv`
 */

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Distributor-Dpid',
};

export const MIN_VALIDATED_STREAM_SECONDS = 30;

export const KNOWN_DISTRIBUTOR_DPIDS = {
  PADPIDA2021051401A: 'Afromail',
  PADPIDA2010090201R: 'RouteNote',
  PADPIDA2013042401U: 'DistroKid',
  PADPIDA2007081601G: 'TuneCore',
  PADPIDA2008120301W: 'Believe Digital',
  PADPIDA2011072101T: 'ONErpm',
  PADPIDA2007050901K: 'CD Baby',
  PADPIDA2009101501M: 'The Orchard',
  PADPIDA2010032201F: 'FUGA',
  PADPIDA2012061801S: 'Symphonic Distribution',
  PADPIDA2011021401E: 'EMPIRE',
  PADPIDA2012090401D: 'Ditto Music',
  PADPIDA2009040101A: 'AWAL',
};

const inMemoryDsrStore = {
  streamEvents: [],
  outgoingFiles: new Map(), // key: `/outgoing/{dpid}/reports/...` -> { content, metadata }
  reportsIndex: [],
};

export function resetDsrInMemoryStore() {
  inMemoryDsrStore.streamEvents.length = 0;
  inMemoryDsrStore.outgoingFiles.clear();
  inMemoryDsrStore.reportsIndex.length = 0;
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

/**
 * Returns the previous calendar month in `YYYY-MM` format for a given Date
 * (used when the monthly cron triggers on the 1st of the month).
 */
export function getPreviousMonthPeriod(referenceDate = new Date()) {
  const d = new Date(referenceDate);
  let year = d.getUTCFullYear();
  let month = d.getUTCMonth(); // 0-indexed (0 = Jan -> previous month is Dec of year-1)
  if (month === 0) {
    year -= 1;
    month = 12;
  }
  return `${year}-${String(month).padStart(2, '0')}`;
}

function sanitizeCell(value, delimiter) {
  const str = String(value ?? '').replace(/[\r\n]+/g, ' ').trim();
  if (delimiter === '\t') {
    return str.replace(/\t+/g, ' ');
  }
  if (str.includes(',') || str.includes('"')) {
    return `"${str.replace(/"/g, '""')}"`;
  }
  return str;
}

/**
 * Records one or more stream playback events and classifies whether each stream
 * qualifies as a validated royalty-bearing stream (`durationSeconds >= 30`).
 */
export async function recordStreamEvents(rawEvents, env = {}) {
  const list = Array.isArray(rawEvents) ? rawEvents : [rawEvents];
  const db = env?.DUNDA_DB ?? null;

  let validatedCount = 0;
  let ignoredSub30sCount = 0;
  const recorded = [];

  for (const item of list) {
    const isrc = String(item?.isrc ?? '').trim().toUpperCase();
    if (!isrc) {
      const err = new Error('Stream event requires a valid track ISRC.');
      err.status = 400;
      throw err;
    }

    const senderDpid = String(
      item?.senderDpid ?? item?.distributorDpid ?? 'PADPIDA2021051401A',
    ).trim();
    const distributorName = String(
      item?.distributorName ??
        KNOWN_DISTRIBUTOR_DPIDS[senderDpid] ??
        'Universal DDEX Distributor',
    ).trim();
    const upc = String(item?.upc ?? '000000000000').trim();
    const title = String(item?.title ?? 'Untitled Track').trim();
    const displayArtist = String(
      item?.displayArtist ?? item?.artist ?? 'Dunda Artist',
    ).trim();
    const territoryCode = String(
      item?.territory ?? item?.territoryCode ?? 'ZM',
    )
      .trim()
      .toUpperCase();
    const commercialModel = String(
      item?.commercialModel ?? 'SubscriptionModel',
    ).trim();
    const useType = String(item?.useType ?? 'OnDemandStream').trim();
    const durationSeconds = Math.max(
      0,
      Math.round(Number(item?.durationSeconds ?? item?.streamDurationSeconds ?? 0)),
    );
    const isValidated = durationSeconds >= MIN_VALIDATED_STREAM_SECONDS;
    const streamedAt = item?.streamedAt
      ? new Date(item.streamedAt).toISOString()
      : new Date().toISOString();
    const reportingPeriod = String(
      item?.reportingPeriod ?? streamedAt.slice(0, 7),
    ).trim();
    const countMultiplier = Math.max(1, Math.round(Number(item?.streamCount ?? 1)));

    for (let i = 0; i < countMultiplier; i++) {
      const eventRecord = {
        eventId: `evt_${Date.now()}_${inMemoryDsrStore.streamEvents.length + 1}_${i}`,
        reportingPeriod,
        senderDpid,
        distributorName,
        upc,
        isrc,
        title,
        displayArtist,
        territoryCode,
        commercialModel,
        useType,
        durationSeconds,
        isValidated,
        streamedAt,
      };
      inMemoryDsrStore.streamEvents.push(eventRecord);

      if (db && typeof db.prepare === 'function') {
        await db
          .prepare(
            `INSERT INTO ddex_stream_events (
              event_id, reporting_period, sender_dpid, distributor_name,
              upc, isrc, title, display_artist, territory_code,
              commercial_model, use_type, stream_duration_seconds,
              is_validated, streamed_at
            ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14)`,
          )
          .bind(
            eventRecord.eventId,
            eventRecord.reportingPeriod,
            eventRecord.senderDpid,
            eventRecord.distributorName,
            eventRecord.upc,
            eventRecord.isrc,
            eventRecord.title,
            eventRecord.displayArtist,
            eventRecord.territoryCode,
            eventRecord.commercialModel,
            eventRecord.useType,
            eventRecord.durationSeconds,
            eventRecord.isValidated ? 1 : 0,
            eventRecord.streamedAt,
          )
          .run();
      }
    }

    if (isValidated) {
      validatedCount += countMultiplier;
    } else {
      ignoredSub30sCount += countMultiplier;
    }
    recorded.push({
      isrc,
      senderDpid,
      distributorName,
      territoryCode,
      durationSeconds,
      streamCount: countMultiplier,
      isValidated,
      reportingPeriod,
    });
  }

  return {
    ok: true,
    minValidatedStreamSeconds: MIN_VALIDATED_STREAM_SECONDS,
    validatedStreamsAdded: validatedCount,
    ignoredSub30sStreams: ignoredSub30sCount,
    events: recorded,
  };
}

/**
 * Formats a standardized DDEX DSR Flat-File (TSV or CSV) for a single `SenderDPID`.
 */
export function buildDistributorDsrFlatFile({
  reportingPeriod,
  senderDpid,
  distributorName,
  rows,
  ratePerStreamZmw,
  fxZmwPerUsd,
  format = 'TSV',
  generatedAtIso = new Date().toISOString(),
}) {
  const isCsv = String(format).toUpperCase() === 'CSV';
  const delimiter = isCsv ? ',' : '\t';
  const cell = (v) => sanitizeCell(v, delimiter);

  const lines = [];

  // 1. DDEX DSR Header Comment & Metadata Block
  lines.push(
    [
      'HEAD',
      'DDEX-DSR-FLAT-1.0',
      `DSP=DUNDA_MUSIC`,
      `RECIPIENT_DPID=${cell(senderDpid)}`,
      `RECIPIENT_NAME=${cell(distributorName)}`,
      `PERIOD=${cell(reportingPeriod)}`,
      `GENERATED_AT=${cell(generatedAtIso)}`,
      `MIN_STREAM_SEC=${MIN_VALIDATED_STREAM_SECONDS}`,
    ].join(delimiter),
  );

  // 2. Column Header Row
  const columns = [
    'RECORD_TYPE',
    'REPORTING_PERIOD',
    'SENDER_DPID',
    'DISTRIBUTOR_NAME',
    'UPC',
    'ISRC',
    'TITLE',
    'ARTIST',
    'TERRITORY',
    'COMMERCIAL_MODEL',
    'USE_TYPE',
    'VALIDATED_STREAMS_30S',
    'RATE_PER_STREAM_ZMW',
    'ROYALTY_OWED_ZMW',
    'FX_RATE_ZMW_PER_USD',
    'ROYALTY_OWED_USD',
    'CURRENCY_LOCAL',
    'CURRENCY_SETTLEMENT',
  ];
  lines.push(columns.join(delimiter));

  let totalValidatedStreams = 0;
  let totalRoyaltyZmw = 0;
  let totalRoyaltyUsd = 0;

  for (const row of rows) {
    const streams = Number(row.validatedStreams ?? 0);
    const royaltyZmw = Number((streams * ratePerStreamZmw).toFixed(4));
    const royaltyUsd = Number((royaltyZmw / fxZmwPerUsd).toFixed(4));

    totalValidatedStreams += streams;
    totalRoyaltyZmw += royaltyZmw;
    totalRoyaltyUsd += royaltyUsd;

    lines.push(
      [
        'SR01',
        cell(reportingPeriod),
        cell(senderDpid),
        cell(distributorName),
        cell(row.upc),
        cell(row.isrc),
        cell(row.title),
        cell(row.displayArtist),
        cell(row.territoryCode),
        cell(row.commercialModel),
        cell(row.useType),
        String(streams),
        ratePerStreamZmw.toFixed(4),
        royaltyZmw.toFixed(4),
        fxZmwPerUsd.toFixed(4),
        royaltyUsd.toFixed(4),
        'ZMW',
        'USD',
      ].join(delimiter),
    );
  }

  // 3. Summary & Footer Rows
  lines.push(
    [
      'SY01',
      cell(reportingPeriod),
      cell(senderDpid),
      cell(distributorName),
      `DISTINCT_ISRCS=${rows.length}`,
      `TOTAL_VALIDATED_STREAMS=${totalValidatedStreams}`,
      `TOTAL_ROYALTY_ZMW=${totalRoyaltyZmw.toFixed(4)}`,
      `TOTAL_ROYALTY_USD=${totalRoyaltyUsd.toFixed(4)}`,
    ].join(delimiter),
  );
  lines.push(
    [
      'FOOT',
      `DATA_ROWS=${rows.length}`,
      `TOTAL_STREAMS=${totalValidatedStreams}`,
      'STATUS=COMPLETE',
    ].join(delimiter),
  );

  return {
    content: `${lines.join('\n')}\n`,
    totalDistinctIsrcs: rows.length,
    totalValidatedStreams,
    totalRoyaltyZmw: Number(totalRoyaltyZmw.toFixed(4)),
    totalRoyaltyUsd: Number(totalRoyaltyUsd.toFixed(4)),
  };
}

/**
 * Generates one DSR flat file per `SenderDPID` for the target `reportingPeriod` (`YYYY-MM`)
 * and places each file into `/outgoing/{distributor_dpid}/reports/`.
 */
export async function generateMonthlyDsrReports({
  reportingPeriod,
  targetSenderDpid = null,
  format = 'TSV',
  env = {},
  triggerSource = 'manual',
}) {
  const period = String(reportingPeriod || getPreviousMonthPeriod()).trim();
  const normFormat = String(format || 'TSV').toUpperCase() === 'CSV' ? 'CSV' : 'TSV';
  const ext = normFormat === 'CSV' ? 'csv' : 'tsv';
  const contentType =
    normFormat === 'CSV'
      ? 'text/csv; charset=utf-8'
      : 'text/tab-separated-values; charset=utf-8';

  const ratePerStreamZmw = Number(env?.DUNDA_RATE_PER_STREAM_ZMW ?? 0.065);
  const fxZmwPerUsd = Number(env?.DUNDA_FX_ZMW_PER_USD ?? 26.0);
  const bucket = env?.DUNDA_MEDIA_BUCKET ?? null;
  const db = env?.DUNDA_DB ?? null;
  const nowIso = new Date().toISOString();

  // Group validated streams (>= 30s) by SenderDPID -> (ISRC + Territory + CommercialModel + UseType)
  const matchingEvents = inMemoryDsrStore.streamEvents.filter(
    (e) =>
      e.reportingPeriod === period &&
      e.isValidated &&
      (!targetSenderDpid ||
        e.senderDpid.toLowerCase() === targetSenderDpid.toLowerCase()),
  );

  const byDpid = new Map();
  for (const ev of matchingEvents) {
    if (!byDpid.has(ev.senderDpid)) {
      byDpid.set(ev.senderDpid, {
        senderDpid: ev.senderDpid,
        distributorName: ev.distributorName,
        rowsByKey: new Map(),
      });
    }
    const group = byDpid.get(ev.senderDpid);
    const rowKey = `${ev.isrc}::${ev.territoryCode}::${ev.commercialModel}::${ev.useType}`;
    const existing = group.rowsByKey.get(rowKey);
    if (existing) {
      existing.validatedStreams += 1;
    } else {
      group.rowsByKey.set(rowKey, {
        upc: ev.upc,
        isrc: ev.isrc,
        title: ev.title,
        displayArtist: ev.displayArtist,
        territoryCode: ev.territoryCode,
        commercialModel: ev.commercialModel,
        useType: ev.useType,
        validatedStreams: 1,
      });
    }
  }

  const generatedReports = [];

  for (const [senderDpid, group] of byDpid.entries()) {
    const rows = Array.from(group.rowsByKey.values()).sort((a, b) =>
      a.isrc.localeCompare(b.isrc),
    );
    const built = buildDistributorDsrFlatFile({
      reportingPeriod: period,
      senderDpid,
      distributorName: group.distributorName,
      rows,
      ratePerStreamZmw,
      fxZmwPerUsd,
      format: normFormat,
      generatedAtIso: nowIso,
    });

    const fileName = `DSR_DUNDA_${senderDpid}_${period}.${ext}`;
    const outgoingPath = `/outgoing/${senderDpid}/reports/${fileName}`;
    const r2Key = `outgoing/${senderDpid}/reports/${fileName}`;

    if (bucket && typeof bucket.put === 'function') {
      await bucket.put(r2Key, built.content, {
        httpMetadata: { contentType },
        customMetadata: {
          reportingPeriod: period,
          senderDpid,
          distributorName: group.distributorName,
          totalValidatedStreams: String(built.totalValidatedStreams),
          totalRoyaltyZmw: String(built.totalRoyaltyZmw),
          totalRoyaltyUsd: String(built.totalRoyaltyUsd),
        },
      });
    }

    const reportMeta = {
      reportId: `dsr_${period}_${senderDpid}_${normFormat}`,
      reportingPeriod: period,
      senderDpid,
      distributorName: group.distributorName,
      outgoingPath,
      r2Key,
      format: normFormat,
      totalDistinctIsrcs: built.totalDistinctIsrcs,
      totalValidatedStreams: built.totalValidatedStreams,
      totalRoyaltyZmw: built.totalRoyaltyZmw,
      totalRoyaltyUsd: built.totalRoyaltyUsd,
      generatedAt: nowIso,
    };

    inMemoryDsrStore.outgoingFiles.set(outgoingPath, {
      ...reportMeta,
      content: built.content,
      contentType,
    });

    inMemoryDsrStore.reportsIndex = [
      ...inMemoryDsrStore.reportsIndex.filter(
        (r) => r.reportId !== reportMeta.reportId,
      ),
      reportMeta,
    ];

    if (db && typeof db.prepare === 'function') {
      await db
        .prepare(
          `INSERT INTO ddex_dsr_reports (
            report_id, reporting_period, sender_dpid, distributor_name,
            outgoing_path, r2_key, format, total_distinct_isrcs,
            total_validated_streams, total_royalty_zmw, total_royalty_usd, generated_at
          ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12)
          ON CONFLICT(reporting_period, sender_dpid, format) DO UPDATE SET
            outgoing_path = excluded.outgoing_path,
            r2_key = excluded.r2_key,
            total_distinct_isrcs = excluded.total_distinct_isrcs,
            total_validated_streams = excluded.total_validated_streams,
            total_royalty_zmw = excluded.total_royalty_zmw,
            total_royalty_usd = excluded.total_royalty_usd,
            generated_at = excluded.generated_at`,
        )
        .bind(
          reportMeta.reportId,
          reportMeta.reportingPeriod,
          reportMeta.senderDpid,
          reportMeta.distributorName,
          reportMeta.outgoingPath,
          reportMeta.r2Key,
          reportMeta.format,
          reportMeta.totalDistinctIsrcs,
          reportMeta.totalValidatedStreams,
          reportMeta.totalRoyaltyZmw,
          reportMeta.totalRoyaltyUsd,
          reportMeta.generatedAt,
        )
        .run();
    }

    generatedReports.push(reportMeta);
  }

  return {
    ok: true,
    worker: 'dunda-dsr-reporter',
    triggerSource,
    reportingPeriod: period,
    format: normFormat,
    ratePerStreamZmw,
    fxZmwPerUsd,
    reportsGeneratedCount: generatedReports.length,
    reports: generatedReports,
  };
}

export async function handleDsrReporterRequest(request, env = {}) {
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '') || '/';

  try {
    if (path === '/' || path === '/dsr/health') {
      return jsonResponse({
        ok: true,
        service: 'dunda-dsr-reporter',
        cronSchedule: '0 0 1 * *',
        cronDescription: '1st of every month at 00:00 UTC',
        minValidatedStreamSeconds: MIN_VALIDATED_STREAM_SECONDS,
        outgoingFolderPattern: '/outgoing/{distributor_dpid}/reports/',
        defaultTerritory: 'ZM',
        currencies: ['ZMW', 'USD'],
        endpoints: [
          '/dsr/health',
          '/dsr/stream-event',
          '/dsr/generate',
          '/dsr/outgoing',
          '/dsr/download',
        ],
      });
    }

    if (path === '/dsr/stream-event' && request.method === 'POST') {
      const body = await request.json().catch(() => ({}));
      const payload = Array.isArray(body?.events) ? body.events : body;
      const res = await recordStreamEvents(payload, env);
      return jsonResponse(res, 201);
    }

    if (path === '/dsr/generate' && request.method === 'POST') {
      const body = await request.json().catch(() => ({}));
      const reportingPeriod =
        url.searchParams.get('period') ||
        body?.reportingPeriod ||
        body?.period ||
        getPreviousMonthPeriod();
      const targetSenderDpid =
        url.searchParams.get('dpid') ||
        body?.senderDpid ||
        body?.dpid ||
        null;
      const format =
        url.searchParams.get('format') || body?.format || 'TSV';

      const result = await generateMonthlyDsrReports({
        reportingPeriod,
        targetSenderDpid,
        format,
        env,
        triggerSource: 'api',
      });
      return jsonResponse(result, 201);
    }

    if (path === '/dsr/outgoing' && request.method === 'GET') {
      const dpidFilter = url.searchParams.get('dpid')?.trim() ?? '';
      const periodFilter = url.searchParams.get('period')?.trim() ?? '';

      let reports = [...inMemoryDsrStore.reportsIndex];
      if (dpidFilter) {
        reports = reports.filter(
          (r) => r.senderDpid.toLowerCase() === dpidFilter.toLowerCase(),
        );
      }
      if (periodFilter) {
        reports = reports.filter((r) => r.reportingPeriod === periodFilter);
      }
      return jsonResponse({
        ok: true,
        service: 'dunda-dsr-reporter',
        count: reports.length,
        reports,
      });
    }

    if (path === '/dsr/download' && request.method === 'GET') {
      let requestedPath = url.searchParams.get('path')?.trim() ?? '';
      const dpid = url.searchParams.get('dpid')?.trim() ?? '';
      const period = url.searchParams.get('period')?.trim() ?? '';
      const format = (url.searchParams.get('format') || 'tsv').toLowerCase();

      if (!requestedPath && dpid && period) {
        requestedPath = `/outgoing/${dpid}/reports/DSR_DUNDA_${dpid}_${period}.${format}`;
      }
      if (requestedPath && !requestedPath.startsWith('/')) {
        requestedPath = `/${requestedPath}`;
      }

      const stored = inMemoryDsrStore.outgoingFiles.get(requestedPath);
      if (!stored) {
        return jsonResponse(
          { error: `DSR report not found at path: ${requestedPath}` },
          404,
        );
      }

      return new Response(stored.content, {
        status: 200,
        headers: {
          'Content-Type': stored.contentType,
          'Content-Disposition': `attachment; filename="${requestedPath.split('/').pop()}"`,
          ...CORS_HEADERS,
        },
      });
    }

    return jsonResponse(
      { error: `Not found on dunda-dsr-reporter: ${path}` },
      404,
    );
  } catch (err) {
    const status = Number(err?.status ?? 500);
    return jsonResponse(
      { error: err?.message ?? 'Internal DSR reporter worker error' },
      status >= 400 && status < 600 ? status : 500,
    );
  }
}

export default {
  fetch(request, env) {
    return handleDsrReporterRequest(request, env);
  },

  /**
   * Cloudflare Scheduled Cron Handler (`0 0 1 * *` — 1st of every month at 00:00 UTC).
   * Automatically generates one DSR flat file per `SenderDPID` for the previous month
   * and writes it to `/outgoing/{distributor_dpid}/reports/`.
   */
  async scheduled(event, env, ctx) {
    const scheduledTime = event?.scheduledTime
      ? new Date(event.scheduledTime)
      : new Date();
    const reportingPeriod = getPreviousMonthPeriod(scheduledTime);
    const task = generateMonthlyDsrReports({
      reportingPeriod,
      format: 'TSV',
      env,
      triggerSource: 'cron:0 0 1 * *',
    });
    if (ctx && typeof ctx.waitUntil === 'function') {
      ctx.waitUntil(task);
    }
    return task;
  },
};
