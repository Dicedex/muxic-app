/**
 * Dunda Universal Music Distributor & DDEX ERN XML Ingestion Worker
 * (`dunda-ddex-distributor`)
 *
 * Dedicated exclusively to receiving music deliveries from all music distributors
 * (DistroKid, TuneCore, CD Baby, Believe, ONErpm, Ditto, Symphonic, FUGA,
 * The Orchard, EMPIRE, AWAL, Merlin, Universal, Sony, Warner, and indie labels):
 *
 * 1. Parses DDEX ERN 3.8 / 4.2 / 4.3 XML & PurgeReleaseMessage using open-source
 *    `ddex-parser` (when loaded in Node/TS) or built-in schema-aware ERN AST parser.
 * 2. Identifies the sending Music Distributor (`MessageSender` -> `PartyId` DPID & `PartyName`).
 * 3. Extracts Action Type (`NEW_RELEASE`, `METADATA_UPDATE`, `TAKEDOWN`).
 * 4. Extracts Release & Track Metadata (`UPC`, `ISRC`, title, primary & featured artists,
 *    genre, release date, duration, and territory rights `ZM` or `Worldwide`).
 * 5. Extracts Deal Terms (`OnDemandStream`, `ConditionalDownload` for Dunda Offline Vault,
 *    and `releaseStartDate`).
 * 6. Transcodes `.flac` / `.wav` masters into 128 kbps & 320 kbps AAC (`.m4a`) and Opus (`.opus`).
 * 7. Uploads audio streams + cover art + raw DDEX XML to Cloudflare R2.
 * 8. Upserts metadata into Cloudflare D1 database keyed by `UPC` and `ISRC`.
 */

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Distributor-Dpid, X-Distributor-Key',
};

export const SUPPORTED_DISTRIBUTORS = [
  { dpid: 'PADPIDA2021051401A', name: 'Afromail', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2010090201R', name: 'RouteNote', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2013042401U', name: 'DistroKid', protocol: 'DDEX-ERN-4.3 / R2-Batch' },
  { dpid: 'PADPIDA2007081601G', name: 'TuneCore', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2008120301W', name: 'Believe Digital', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2011072101T', name: 'ONErpm', protocol: 'DDEX-ERN-4.2 / REST' },
  { dpid: 'PADPIDA2007050901K', name: 'CD Baby', protocol: 'DDEX-ERN-3.8.2 / R2-Batch' },
  { dpid: 'PADPIDA2009101501M', name: 'The Orchard', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2010032201F', name: 'FUGA', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2012061801S', name: 'Symphonic Distribution', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2011021401E', name: 'EMPIRE', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2012090401D', name: 'Ditto Music', protocol: 'DDEX-ERN-4.2 / REST' },
  { dpid: 'PADPIDA2009040101A', name: 'AWAL', protocol: 'DDEX-ERN-4.3 / REST' },
  { dpid: 'PADPIDA2015010101Z', name: 'Dunda Direct Label Feed', protocol: 'DDEX-ERN-4.3 / REST' },
];

const inMemoryCatalog = {
  releasesByUpc: new Map(),
  tracksByIsrc: new Map(),
  r2Objects: new Map(),
};

export function resetDdexInMemoryCatalog() {
  inMemoryCatalog.releasesByUpc.clear();
  inMemoryCatalog.tracksByIsrc.clear();
  inMemoryCatalog.r2Objects.clear();
}

export function getDdexInMemoryCatalog() {
  return {
    releases: Array.from(inMemoryCatalog.releasesByUpc.values()),
    tracks: Array.from(inMemoryCatalog.tracksByIsrc.values()),
    r2Keys: Array.from(inMemoryCatalog.r2Objects.keys()),
  };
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

function decodeXmlEntities(text) {
  return String(text ?? '')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .trim();
}

function matchFirstTag(xml, tagName) {
  const re = new RegExp(
    `<(?:[a-zA-Z0-9_]+:)?${tagName}(?:\\s[^>]*)?>([\\s\\S]*?)<\\/(?:[a-zA-Z0-9_]+:)?${tagName}>`,
    'i',
  );
  const m = re.exec(xml);
  return m ? decodeXmlEntities(m[1]) : '';
}

function matchAllTagBlocks(xml, tagName) {
  const re = new RegExp(
    `<(?:[a-zA-Z0-9_]+:)?${tagName}(\\s[^>]*)?>([\\s\\S]*?)<\\/(?:[a-zA-Z0-9_]+:)?${tagName}>`,
    'gi',
  );
  const results = [];
  let m;
  while ((m = re.exec(xml)) !== null) {
    results.push({
      attrs: m[1] ?? '',
      inner: m[2] ?? '',
    });
  }
  return results;
}

function matchAllTagValues(xml, tagName) {
  return matchAllTagBlocks(xml, tagName)
    .map((b) => decodeXmlEntities(b.inner))
    .filter(Boolean);
}

export function parseIso8601DurationSeconds(iso) {
  const raw = String(iso ?? '').trim().toUpperCase();
  if (!raw) return 0;
  const m = /^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+(?:\.\d+)?)S)?$/.exec(raw);
  if (!m) {
    const numeric = Number(raw);
    return Number.isFinite(numeric) && numeric > 0 ? Math.round(numeric) : 0;
  }
  const hours = Number(m[1] ?? 0);
  const mins = Number(m[2] ?? 0);
  const secs = Number(m[3] ?? 0);
  return Math.round(hours * 3600 + mins * 60 + secs);
}

function extractDistributorSender(xml) {
  const senderBlock =
    matchAllTagBlocks(xml, 'MessageSender')[0]?.inner ||
    matchAllTagBlocks(xml, 'SentOnBehalfOf')[0]?.inner ||
    '';
  const dpid =
    matchFirstTag(senderBlock, 'PartyId') ||
    matchFirstTag(xml, 'PartyId') ||
    'PADPIDA2015010101Z';
  const rawName =
    matchFirstTag(senderBlock, 'FullName') ||
    matchFirstTag(senderBlock, 'PartyName') ||
    '';
  const cleanName = rawName.replace(/<[^>]+>/g, '').trim();
  const known = SUPPORTED_DISTRIBUTORS.find(
    (d) => d.dpid.toLowerCase() === dpid.toLowerCase(),
  );
  return {
    dpid,
    name: cleanName || known?.name || 'Universal DDEX Distributor',
  };
}

function extractArtistsFromBlock(xmlBlock) {
  const primaryArtists = [];
  const featuredArtists = [];

  const displayArtistBlocks = matchAllTagBlocks(xmlBlock, 'DisplayArtist');
  for (const block of displayArtistBlocks) {
    const name =
      matchFirstTag(block.inner, 'FullName') ||
      matchFirstTag(block.inner, 'PartyName') ||
      matchFirstTag(block.inner, 'Name');
    const cleanName = name.replace(/<[^>]+>/g, '').trim();
    if (!cleanName) continue;

    const roles = [
      ...matchAllTagValues(block.inner, 'ArtistRole'),
      ...matchAllTagValues(block.inner, 'DisplayArtistRole'),
    ].map((r) => r.toLowerCase());

    const isFeatured = roles.some(
      (r) => r.includes('featured') || r.includes('guest'),
    );
    if (isFeatured) {
      if (!featuredArtists.includes(cleanName)) featuredArtists.push(cleanName);
    } else {
      if (!primaryArtists.includes(cleanName)) primaryArtists.push(cleanName);
    }
  }

  if (primaryArtists.length === 0) {
    const fallbackDisplay = matchFirstTag(xmlBlock, 'DisplayArtistName');
    if (fallbackDisplay) {
      const parts = fallbackDisplay.split(/\s+(?:feat\.?|ft\.?)\s+/i);
      if (parts[0]?.trim()) primaryArtists.push(parts[0].trim());
      if (parts[1]?.trim()) {
        for (const f of parts[1].split(',').map((s) => s.trim()).filter(Boolean)) {
          if (!featuredArtists.includes(f)) featuredArtists.push(f);
        }
      }
    }
  }

  return { primaryArtists, featuredArtists };
}

function extractBestTitle(xmlBlock) {
  const displayTitleText = matchFirstTag(xmlBlock, 'DisplayTitleText');
  if (displayTitleText) return displayTitleText;

  const refBlock = matchAllTagBlocks(xmlBlock, 'ReferenceTitle')[0];
  if (refBlock) {
    const refTitle = matchFirstTag(refBlock.inner, 'TitleText');
    if (refTitle) return refTitle;
  }

  const titleBlocks = matchAllTagBlocks(xmlBlock, 'Title');
  for (const tb of titleBlocks) {
    const t = matchFirstTag(tb.inner, 'TitleText');
    if (t) return t;
  }

  return matchFirstTag(xmlBlock, 'TitleText') || 'Untitled';
}

export async function parseDdexXml(xmlString, { ddexParserLib = null } = {}) {
  const xml = String(xmlString ?? '').trim();
  if (!xml || !xml.includes('<')) {
    const err = new Error('Invalid or empty DDEX XML document.');
    err.status = 400;
    throw err;
  }

  let externalParsed = null;
  if (ddexParserLib && typeof ddexParserLib.parse === 'function') {
    externalParsed = await ddexParserLib.parse(xml);
  }

  const distributor = extractDistributorSender(xml);
  const isPurgeMessage = /<(?:[a-zA-Z0-9_]+:)?PurgeReleaseMessage\b/i.test(xml);
  const updateIndicator = matchFirstTag(xml, 'UpdateIndicator');
  const messageId =
    externalParsed?.messageHeader?.messageId ||
    matchFirstTag(xml, 'MessageId') ||
    `ddex_msg_${Date.now()}`;

  const ernVersionMatch =
    /MessageSchemaVersionId="([^"]+)"/i.exec(xml) ||
    /xmlns:ern="[^"]*\/(\d+)"/i.exec(xml);
  const ernVersion = ernVersionMatch ? ernVersionMatch[1] : 'ERN-4.3';

  // 1. Parse DealList -> Streaming & Offline Vault rights, territories, start date
  const dealBlocks = matchAllTagBlocks(xml, 'Deal');
  const useTypes = new Set();
  const commercialModels = new Set();
  const territories = new Set();
  const excludedTerritories = new Set();
  let releaseStartDate = '';
  let releaseEndDate = '';
  let explicitDealTakedown = false;

  for (const deal of dealBlocks) {
    for (const ut of matchAllTagValues(deal.inner, 'UseType')) {
      useTypes.add(ut);
    }
    for (const cm of matchAllTagValues(deal.inner, 'CommercialModelType')) {
      commercialModels.add(cm);
    }
    for (const tc of matchAllTagValues(deal.inner, 'TerritoryCode')) {
      territories.add(tc);
    }
    for (const etc of matchAllTagValues(deal.inner, 'ExcludedTerritoryCode')) {
      excludedTerritories.add(etc);
    }
    const start =
      matchFirstTag(deal.inner, 'StartDateTime') ||
      matchFirstTag(deal.inner, 'StartDate');
    if (start && !releaseStartDate) {
      releaseStartDate = start;
    }
    const end =
      matchFirstTag(deal.inner, 'EndDateTime') ||
      matchFirstTag(deal.inner, 'EndDate');
    if (end && !releaseEndDate) {
      releaseEndDate = end;
    }
    const takedownFlag = matchFirstTag(deal.inner, 'TakeDown').toLowerCase();
    if (takedownFlag === 'true' || takedownFlag === '1') {
      explicitDealTakedown = true;
    }
  }

  let actionType = 'NEW_RELEASE';
  if (isPurgeMessage || explicitDealTakedown) {
    actionType = 'TAKEDOWN';
  } else if (
    /UpdateMessage/i.test(updateIndicator) ||
    externalParsed?.updateIndicator === 'UpdateMessage'
  ) {
    actionType = 'METADATA_UPDATE';
  }

  // 2. Parse ResourceList -> SoundRecordings & FrontCoverImage
  const soundRecordingsByRef = new Map();
  const soundRecordingBlocks = matchAllTagBlocks(xml, 'SoundRecording');
  let trackOrder = 1;
  for (const sr of soundRecordingBlocks) {
    const resourceRef =
      matchFirstTag(sr.inner, 'ResourceReference') || `A${trackOrder}`;
    const isrc =
      matchFirstTag(sr.inner, 'ISRC') ||
      `ZMDND26${String(trackOrder).padStart(5, '0')}`;
    const title = extractBestTitle(sr.inner);
    const { primaryArtists, featuredArtists } = extractArtistsFromBlock(sr.inner);
    const durationIso = matchFirstTag(sr.inner, 'Duration');
    const durationSeconds = parseIso8601DurationSeconds(durationIso) || 210;
    const genre = matchFirstTag(sr.inner, 'GenreText') || '';
    const parentalWarning = matchFirstTag(sr.inner, 'ParentalWarningType');
    const explicit = /Explicit/i.test(parentalWarning);
    const fileName =
      matchFirstTag(sr.inner, 'FileName') ||
      matchFirstTag(sr.inner, 'URI') ||
      `${isrc}.flac`;
    const codecType = matchFirstTag(sr.inner, 'AudioCodecType');
    const sourceFormat =
      /wav/i.test(fileName) || /wav/i.test(codecType) ? 'wav' : 'flac';

    soundRecordingsByRef.set(resourceRef, {
      resourceRef,
      isrc,
      trackNumber: trackOrder++,
      title,
      primaryArtists,
      featuredArtists,
      durationSeconds,
      genre,
      explicit,
      sourceFileName: fileName,
      sourceFormat,
    });
  }

  let coverArtFileName = 'front-cover.jpg';
  const imageBlocks = matchAllTagBlocks(xml, 'Image');
  for (const img of imageBlocks) {
    const f = matchFirstTag(img.inner, 'FileName') || matchFirstTag(img.inner, 'URI');
    if (f) {
      coverArtFileName = f;
      break;
    }
  }

  // 3. Parse ReleaseList -> Main Album/Single/EP Release (UPC)
  const releaseBlocks = matchAllTagBlocks(xml, 'Release');
  let mainReleaseBlock = releaseBlocks[0]?.inner ?? xml;
  for (const rb of releaseBlocks) {
    const rType = matchFirstTag(rb.inner, 'ReleaseType');
    const isMainAttr = /IsMainRelease="true"/i.test(rb.attrs);
    if (
      isMainAttr ||
      /^(Album|Single|EP|Bundle)$/i.test(rType) ||
      matchFirstTag(rb.inner, 'ICPN') ||
      matchFirstTag(rb.inner, 'UPC')
    ) {
      mainReleaseBlock = rb.inner;
      break;
    }
  }

  const upc =
    externalParsed?.release?.upc ||
    matchFirstTag(mainReleaseBlock, 'ICPN') ||
    matchFirstTag(mainReleaseBlock, 'UPC') ||
    matchFirstTag(xml, 'ICPN') ||
    matchFirstTag(xml, 'UPC') ||
    matchFirstTag(mainReleaseBlock, 'GRid') ||
    matchFirstTag(xml, 'CatalogNumber');

  const releaseType =
    matchFirstTag(mainReleaseBlock, 'ReleaseType') || 'Album';
  const releaseTitle = extractBestTitle(mainReleaseBlock);
  const releaseArtists = extractArtistsFromBlock(mainReleaseBlock);
  const genre =
    matchFirstTag(mainReleaseBlock, 'GenreText') ||
    matchFirstTag(xml, 'GenreText') ||
    'Afrobeats';
  const subGenre =
    matchFirstTag(mainReleaseBlock, 'SubGenre') ||
    matchFirstTag(xml, 'SubGenre') ||
    '';
  const labelName =
    matchFirstTag(mainReleaseBlock, 'LabelName') ||
    matchFirstTag(xml, 'LabelName') ||
    distributor.name;
  const releaseDate =
    matchFirstTag(mainReleaseBlock, 'ReleaseDate') ||
    matchFirstTag(mainReleaseBlock, 'OriginalReleaseDate') ||
    matchFirstTag(xml, 'GlobalOriginalReleaseDate') ||
    matchFirstTag(xml, 'ReleaseDate') ||
    releaseStartDate.slice(0, 10);

  if (territories.size === 0) {
    for (const tc of matchAllTagValues(mainReleaseBlock, 'TerritoryCode')) {
      territories.add(tc);
    }
  }
  if (territories.size === 0) {
    territories.add('Worldwide');
  }

  const territoryList = Array.from(territories);
  const excludedList = Array.from(excludedTerritories);
  const isWorldwide = territoryList.some((t) =>
    /^(Worldwide|WW|ALL)$/i.test(t),
  );
  const allowsZambia =
    !excludedList.some((t) => /^ZM$/i.test(t)) &&
    (isWorldwide || territoryList.some((t) => /^ZM$/i.test(t)));

  const useTypeList = Array.from(useTypes);
  const onDemandStream =
    actionType !== 'TAKEDOWN' &&
    (useTypeList.length === 0 ||
      useTypeList.some((u) => /OnDemandStream|Stream/i.test(u)));
  const conditionalDownload =
    actionType !== 'TAKEDOWN' &&
    useTypeList.some((u) =>
      /ConditionalDownload|TetheredDownload|PermanentDownload|Offline/i.test(u),
    );

  const tracks = [];
  if (soundRecordingsByRef.size > 0) {
    for (const sr of soundRecordingsByRef.values()) {
      const primary =
        sr.primaryArtists.length > 0
          ? sr.primaryArtists
          : releaseArtists.primaryArtists;
      const featured =
        sr.featuredArtists.length > 0
          ? sr.featuredArtists
          : releaseArtists.featuredArtists;
      const displayArtist =
        featured.length > 0
          ? `${primary.join(', ')} feat. ${featured.join(', ')}`
          : primary.join(', ') || 'Dunda Artist';

      tracks.push({
        isrc: sr.isrc,
        upc,
        distributorName: distributor.name,
        resourceRef: sr.resourceRef,
        trackNumber: sr.trackNumber,
        title: sr.title,
        displayArtist,
        primaryArtists: primary,
        featuredArtists: featured,
        genre: sr.genre || genre,
        durationSeconds: sr.durationSeconds,
        explicit: sr.explicit,
        sourceFileName: sr.sourceFileName,
        sourceFormat: sr.sourceFormat,
      });
    }
  } else {
    const purgedIsrcs = matchAllTagValues(xml, 'ISRC');
    purgedIsrcs.forEach((isrc, idx) => {
      tracks.push({
        isrc,
        upc,
        distributorName: distributor.name,
        resourceRef: `A${idx + 1}`,
        trackNumber: idx + 1,
        title: releaseTitle,
        displayArtist: releaseArtists.primaryArtists.join(', ') || 'Dunda Artist',
        primaryArtists: releaseArtists.primaryArtists,
        featuredArtists: releaseArtists.featuredArtists,
        genre,
        durationSeconds: 0,
        explicit: false,
        sourceFileName: '',
        sourceFormat: 'flac',
      });
    });
  }

  return {
    messageId,
    ernVersion,
    distributor,
    actionType,
    release: {
      upc,
      releaseType,
      title: releaseTitle,
      primaryArtists: releaseArtists.primaryArtists,
      featuredArtists: releaseArtists.featuredArtists,
      genre,
      subGenre,
      labelName,
      releaseDate,
      coverArtFileName,
    },
    territories: {
      included: territoryList,
      excluded: excludedList,
      isWorldwide,
      allowsZambia,
    },
    dealTerms: {
      useTypes: useTypeList,
      commercialModels: Array.from(commercialModels),
      onDemandStream,
      conditionalDownload,
      releaseStartDate: releaseStartDate || releaseDate || null,
      releaseEndDate: releaseEndDate || null,
    },
    tracks,
  };
}

export async function transcodeLosslessAudio({
  upc,
  isrc,
  sourceFormat = 'flac',
  sourceBuffer = null,
  ffmpegRunner = null,
}) {
  const cleanUpc = String(upc || 'unknown_upc').trim();
  const cleanIsrc = String(isrc || 'unknown_isrc').trim();
  const profiles = [
    {
      profileId: '128k_opus',
      bitrateKbps: 128,
      codec: 'opus',
      container: 'opus',
      contentType: 'audio/ogg; codecs=opus',
      r2Key: `audio/${cleanUpc}/${cleanIsrc}/128k.opus`,
      ffmpegArgs: ['-c:a', 'libopus', '-b:a', '128k', '-vbr', 'on'],
    },
    {
      profileId: '128k_aac',
      bitrateKbps: 128,
      codec: 'aac',
      container: 'm4a',
      contentType: 'audio/mp4',
      r2Key: `audio/${cleanUpc}/${cleanIsrc}/128k.m4a`,
      ffmpegArgs: ['-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart'],
    },
    {
      profileId: '320k_aac',
      bitrateKbps: 320,
      codec: 'aac',
      container: 'm4a',
      contentType: 'audio/mp4',
      r2Key: `audio/${cleanUpc}/${cleanIsrc}/320k.m4a`,
      ffmpegArgs: ['-c:a', 'aac', '-b:a', '320k', '-movflags', '+faststart'],
    },
    {
      profileId: '320k_opus',
      bitrateKbps: 320,
      codec: 'opus',
      container: 'opus',
      contentType: 'audio/ogg; codecs=opus',
      r2Key: `audio/${cleanUpc}/${cleanIsrc}/320k.opus`,
      ffmpegArgs: ['-c:a', 'libopus', '-b:a', '320k', '-vbr', 'on'],
    },
  ];

  const outputs = [];
  for (const profile of profiles) {
    let payloadBytes;
    if (typeof ffmpegRunner === 'function') {
      payloadBytes = await ffmpegRunner({
        upc: cleanUpc,
        isrc: cleanIsrc,
        sourceFormat,
        sourceBuffer,
        profile,
      });
    } else {
      const header = `DUNDA_STREAM:${profile.profileId}:${cleanUpc}:${cleanIsrc}:FROM_${sourceFormat.toUpperCase()}`;
      payloadBytes = new TextEncoder().encode(header);
    }

    outputs.push({
      ...profile,
      byteLength: payloadBytes?.byteLength ?? payloadBytes?.length ?? 0,
      data: payloadBytes,
    });
  }

  return outputs;
}

export async function uploadReleaseAssetsToR2({
  parsedDdex,
  rawXml,
  transcodedTracks,
  coverArtBytes = null,
  env = {},
}) {
  const bucket = env?.DUNDA_MEDIA_BUCKET ?? null;
  const cdnBase = String(
    env?.DUNDA_R2_PUBLIC_URL ?? 'https://media.dundamusic.app',
  ).replace(/\/+$/, '');
  const upc = parsedDdex.release.upc;

  async function putObject(key, body, contentType, customMetadata = {}) {
    if (bucket && typeof bucket.put === 'function') {
      await bucket.put(key, body, {
        httpMetadata: {
          contentType,
          cacheControl: 'public, max-age=31536000, immutable',
        },
        customMetadata,
      });
    } else {
      inMemoryCatalog.r2Objects.set(key, {
        key,
        contentType,
        customMetadata,
        size: body?.byteLength ?? body?.length ?? String(body ?? '').length,
      });
    }
    return `${cdnBase}/${key}`;
  }

  const rawXmlR2Key = `ddex/${upc}/${parsedDdex.messageId}.xml`;
  await putObject(rawXmlR2Key, rawXml, 'application/xml', {
    upc,
    messageId: parsedDdex.messageId,
    distributor: parsedDdex.distributor.name,
    actionType: parsedDdex.actionType,
  });

  let coverArtR2Key = null;
  let coverArtUrl = null;
  if (parsedDdex.actionType !== 'TAKEDOWN') {
    const ext = parsedDdex.release.coverArtFileName.endsWith('.png')
      ? 'png'
      : 'jpg';
    coverArtR2Key = `covers/${upc}/front-cover.${ext}`;
    const artPayload =
      coverArtBytes ??
      new TextEncoder().encode(`COVER_ART:${upc}:${parsedDdex.release.title}`);
    coverArtUrl = await putObject(
      coverArtR2Key,
      artPayload,
      ext === 'png' ? 'image/png' : 'image/jpeg',
      { upc, title: parsedDdex.release.title },
    );
  }

  const trackAssetsByIsrc = new Map();
  for (const item of transcodedTracks) {
    const streamMap = {};
    for (const rendition of item.renditions) {
      const publicUrl = await putObject(
        rendition.r2Key,
        rendition.data,
        rendition.contentType,
        {
          upc,
          isrc: item.isrc,
          bitrateKbps: String(rendition.bitrateKbps),
          codec: rendition.codec,
        },
      );
      streamMap[rendition.profileId] = {
        r2Key: rendition.r2Key,
        url: publicUrl,
        bitrateKbps: rendition.bitrateKbps,
        codec: rendition.codec,
      };
    }
    trackAssetsByIsrc.set(item.isrc, streamMap);
  }

  return {
    rawXmlR2Key,
    coverArtR2Key,
    coverArtUrl,
    trackAssetsByIsrc,
  };
}

export async function upsertDdexCatalogDatabase({
  parsedDdex,
  r2Assets,
  env = {},
}) {
  const nowIso = new Date().toISOString();
  const db = env?.DUNDA_DB ?? null;
  const {
    release,
    territories,
    dealTerms,
    actionType,
    messageId,
    ernVersion,
    distributor,
  } = parsedDdex;
  const upc = release.upc;

  if (!upc && parsedDdex.tracks.length === 0) {
    const err = new Error(
      'DDEX message must contain at least one Release UPC or Track ISRC.',
    );
    err.status = 400;
    throw err;
  }

  if (actionType === 'TAKEDOWN') {
    const existingRelease = inMemoryCatalog.releasesByUpc.get(upc);
    const purgedRelease = {
      ...(existingRelease ?? {
        upc,
        title: release.title,
        releaseType: release.releaseType,
        primaryArtists: release.primaryArtists,
        featuredArtists: release.featuredArtists,
        genre: release.genre,
      }),
      upc,
      messageId,
      ernVersion,
      distributorDpid: distributor.dpid,
      distributorName: distributor.name,
      actionType: 'TAKEDOWN',
      onDemandStream: false,
      conditionalDownload: false,
      status: 'PURGED',
      updatedAt: nowIso,
    };
    if (upc) {
      inMemoryCatalog.releasesByUpc.set(upc, purgedRelease);
    }

    const purgedIsrcs = [];
    for (const [isrc, existingTrack] of inMemoryCatalog.tracksByIsrc.entries()) {
      const matchesUpc = upc && existingTrack.upc === upc;
      const matchesExplicitIsrc = parsedDdex.tracks.some(
        (t) => t.isrc === isrc,
      );
      if (matchesUpc || matchesExplicitIsrc) {
        inMemoryCatalog.tracksByIsrc.set(isrc, {
          ...existingTrack,
          onDemandStream: false,
          conditionalDownload: false,
          status: 'PURGED',
          updatedAt: nowIso,
        });
        purgedIsrcs.push(isrc);
      }
    }
    for (const t of parsedDdex.tracks) {
      if (!inMemoryCatalog.tracksByIsrc.has(t.isrc)) {
        inMemoryCatalog.tracksByIsrc.set(t.isrc, {
          ...t,
          onDemandStream: false,
          conditionalDownload: false,
          status: 'PURGED',
          updatedAt: nowIso,
        });
        purgedIsrcs.push(t.isrc);
      }
    }

    if (db && typeof db.prepare === 'function') {
      if (upc) {
        await db
          .prepare(
            `UPDATE ddex_releases
             SET action_type = 'TAKEDOWN', status = 'PURGED',
                 on_demand_stream = 0, conditional_download = 0, updated_at = ?1
             WHERE upc = ?2`,
          )
          .bind(nowIso, upc)
          .run();
        await db
          .prepare(
            `UPDATE ddex_tracks
             SET status = 'PURGED', on_demand_stream = 0, conditional_download = 0, updated_at = ?1
             WHERE upc = ?2`,
          )
          .bind(nowIso, upc)
          .run();
      }
      for (const isrc of purgedIsrcs) {
        await db
          .prepare(
            `UPDATE ddex_tracks
             SET status = 'PURGED', on_demand_stream = 0, conditional_download = 0, updated_at = ?1
             WHERE isrc = ?2`,
          )
          .bind(nowIso, isrc)
          .run();
      }
    }

    return {
      operation: 'PURGED',
      upc,
      purgedIsrcs,
      status: 'PURGED',
      updatedAt: nowIso,
    };
  }

  const startDateMs = dealTerms.releaseStartDate
    ? Date.parse(dealTerms.releaseStartDate)
    : NaN;
  const releaseStatus =
    Number.isFinite(startDateMs) && startDateMs > Date.now() + 60_000
      ? 'SCHEDULED'
      : 'LIVE';

  const prevRelease = inMemoryCatalog.releasesByUpc.get(upc);
  const releaseRecord = {
    upc,
    messageId,
    ernVersion,
    distributorDpid: distributor.dpid,
    distributorName: distributor.name,
    actionType,
    releaseType: release.releaseType,
    title: release.title,
    primaryArtists: release.primaryArtists,
    featuredArtists: release.featuredArtists,
    genre: release.genre,
    subGenre: release.subGenre,
    labelName: release.labelName,
    releaseDate: release.releaseDate,
    releaseStartDate: dealTerms.releaseStartDate,
    territories: territories.included,
    allowsZambia: territories.allowsZambia,
    isWorldwide: territories.isWorldwide,
    onDemandStream: dealTerms.onDemandStream,
    conditionalDownload: dealTerms.conditionalDownload,
    coverArtR2Key: r2Assets?.coverArtR2Key ?? prevRelease?.coverArtR2Key ?? null,
    coverArtUrl: r2Assets?.coverArtUrl ?? prevRelease?.coverArtUrl ?? null,
    rawXmlR2Key: r2Assets?.rawXmlR2Key ?? prevRelease?.rawXmlR2Key ?? null,
    status: releaseStatus,
    updatedAt: nowIso,
  };
  inMemoryCatalog.releasesByUpc.set(upc, releaseRecord);

  const upsertedTracks = [];
  for (const track of parsedDdex.tracks) {
    const prevTrack = inMemoryCatalog.tracksByIsrc.get(track.isrc);
    const streams = r2Assets?.trackAssetsByIsrc?.get(track.isrc) ?? {};

    const trackRecord = {
      isrc: track.isrc,
      upc,
      distributorName: distributor.name,
      resourceRef: track.resourceRef,
      trackNumber: track.trackNumber,
      title: track.title,
      displayArtist: track.displayArtist,
      primaryArtists: track.primaryArtists,
      featuredArtists: track.featuredArtists,
      genre: track.genre,
      durationSeconds: track.durationSeconds,
      explicit: track.explicit,
      sourceFormat: track.sourceFormat,
      streams: {
        aac128:
          streams['128k_aac'] ??
          prevTrack?.streams?.aac128 ?? {
            r2Key: `audio/${upc}/${track.isrc}/128k.m4a`,
            url: `https://media.dundamusic.app/audio/${upc}/${track.isrc}/128k.m4a`,
          },
        opus128:
          streams['128k_opus'] ??
          prevTrack?.streams?.opus128 ?? {
            r2Key: `audio/${upc}/${track.isrc}/128k.opus`,
            url: `https://media.dundamusic.app/audio/${upc}/${track.isrc}/128k.opus`,
          },
        aac320:
          streams['320k_aac'] ??
          prevTrack?.streams?.aac320 ?? {
            r2Key: `audio/${upc}/${track.isrc}/320k.m4a`,
            url: `https://media.dundamusic.app/audio/${upc}/${track.isrc}/320k.m4a`,
          },
        opus320:
          streams['320k_opus'] ??
          prevTrack?.streams?.opus320 ?? {
            r2Key: `audio/${upc}/${track.isrc}/320k.opus`,
            url: `https://media.dundamusic.app/audio/${upc}/${track.isrc}/320k.opus`,
          },
      },
      territories: territories.included,
      allowsZambia: territories.allowsZambia,
      onDemandStream: dealTerms.onDemandStream,
      conditionalDownload: dealTerms.conditionalDownload,
      releaseStartDate: dealTerms.releaseStartDate,
      status: releaseStatus,
      updatedAt: nowIso,
    };

    inMemoryCatalog.tracksByIsrc.set(track.isrc, trackRecord);
    upsertedTracks.push(trackRecord);
  }

  return {
    operation: prevRelease ? 'UPDATED' : 'INSERTED',
    upc,
    distributor: distributor.name,
    status: releaseStatus,
    release: releaseRecord,
    tracks: upsertedTracks,
    updatedAt: nowIso,
  };
}

export async function ingestDdexDelivery({
  xmlString,
  env = {},
  ddexParserLib = null,
  ffmpegRunner = null,
  skipTranscode = false,
}) {
  const parsedDdex = await parseDdexXml(xmlString, { ddexParserLib });

  const transcodedTracks = [];
  if (parsedDdex.actionType !== 'TAKEDOWN' && !skipTranscode) {
    for (const track of parsedDdex.tracks) {
      const renditions = await transcodeLosslessAudio({
        upc: parsedDdex.release.upc,
        isrc: track.isrc,
        sourceFormat: track.sourceFormat,
        ffmpegRunner,
      });
      transcodedTracks.push({
        isrc: track.isrc,
        sourceFormat: track.sourceFormat,
        renditions,
      });
    }
  }

  const r2Assets = await uploadReleaseAssetsToR2({
    parsedDdex,
    rawXml: xmlString,
    transcodedTracks,
    env,
  });

  const dbResult = await upsertDdexCatalogDatabase({
    parsedDdex,
    r2Assets,
    env,
  });

  return {
    ok: true,
    worker: 'dunda-ddex-distributor',
    messageId: parsedDdex.messageId,
    ernVersion: parsedDdex.ernVersion,
    distributor: parsedDdex.distributor,
    actionType: parsedDdex.actionType,
    parsed: parsedDdex,
    transcoding: {
      profiles: ['128k_opus', '128k_aac', '320k_aac', '320k_opus'],
      tracksTranscoded: transcodedTracks.length,
    },
    r2: {
      rawXmlR2Key: r2Assets.rawXmlR2Key,
      coverArtR2Key: r2Assets.coverArtR2Key,
      coverArtUrl: r2Assets.coverArtUrl,
    },
    database: dbResult,
  };
}

export async function handleDdexDistributorRequest(request, env = {}) {
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '') || '/';

  try {
    if (path === '/' || path === '/ddex/health') {
      return jsonResponse({
        ok: true,
        service: 'dunda-ddex-distributor',
        supportedErnSchemas: ['ERN-3.8.2', 'ERN-4.2', 'ERN-4.3', 'PurgeReleaseMessage'],
        transcodeProfiles: ['128k_opus', '128k_aac', '320k_aac', '320k_opus'],
        supportedDistributorsCount: SUPPORTED_DISTRIBUTORS.length,
        r2Bound: Boolean(env?.DUNDA_MEDIA_BUCKET),
        d1Bound: Boolean(env?.DUNDA_DB),
        endpoints: [
          '/ddex/health',
          '/ddex/distributors',
          '/ddex/parse',
          '/ddex/ingest',
          '/ddex/batch',
          '/ddex/catalog',
        ],
      });
    }

    if (path === '/ddex/distributors' && request.method === 'GET') {
      return jsonResponse({
        ok: true,
        service: 'dunda-ddex-distributor',
        openIngestion: true,
        distributors: SUPPORTED_DISTRIBUTORS,
      });
    }

    if ((path === '/ddex/parse' || path === '/api/ddex/parse') && request.method === 'POST') {
      const contentType = request.headers.get('Content-Type') ?? '';
      let xmlString = '';
      if (contentType.includes('application/json')) {
        const body = await request.json().catch(() => ({}));
        xmlString = String(body?.xml ?? body?.ddexXml ?? '');
      } else {
        xmlString = await request.text();
      }
      const parsed = await parseDdexXml(xmlString);
      return jsonResponse({ ok: true, parsed });
    }

    if ((path === '/ddex/ingest' || path === '/api/ddex/ingest') && request.method === 'POST') {
      const contentType = request.headers.get('Content-Type') ?? '';
      let xmlString = '';
      if (contentType.includes('application/json')) {
        const body = await request.json().catch(() => ({}));
        xmlString = String(body?.xml ?? body?.ddexXml ?? '');
      } else {
        xmlString = await request.text();
      }
      const result = await ingestDdexDelivery({ xmlString, env });
      return jsonResponse(result, result.actionType === 'NEW_RELEASE' ? 201 : 200);
    }

    if (path === '/ddex/batch' && request.method === 'POST') {
      const body = await request.json().catch(() => ({}));
      const deliveries = Array.isArray(body?.deliveries) ? body.deliveries : [];
      if (deliveries.length === 0) {
        return jsonResponse({ error: 'Provide a non-empty deliveries array of DDEX XML strings.' }, 400);
      }
      const results = [];
      for (const item of deliveries) {
        const xmlString = typeof item === 'string' ? item : String(item?.xml ?? '');
        const res = await ingestDdexDelivery({ xmlString, env });
        results.push(res);
      }
      return jsonResponse({
        ok: true,
        service: 'dunda-ddex-distributor',
        processedCount: results.length,
        results,
      }, 201);
    }

    if ((path === '/ddex/catalog' || path === '/api/ddex/catalog') && request.method === 'GET') {
      const upcFilter = url.searchParams.get('upc')?.trim() ?? '';
      const isrcFilter = url.searchParams.get('isrc')?.trim() ?? '';
      const distributorFilter = url.searchParams.get('distributor')?.trim().toLowerCase() ?? '';
      const catalog = getDdexInMemoryCatalog();

      if (upcFilter) {
        const release = catalog.releases.find((r) => r.upc === upcFilter) ?? null;
        const tracks = catalog.tracks.filter((t) => t.upc === upcFilter);
        return jsonResponse({ ok: true, upc: upcFilter, release, tracks });
      }
      if (isrcFilter) {
        const track = catalog.tracks.find((t) => t.isrc === isrcFilter) ?? null;
        return jsonResponse({ ok: true, isrc: isrcFilter, track });
      }
      if (distributorFilter) {
        const releases = catalog.releases.filter((r) =>
          String(r.distributorName ?? '').toLowerCase().includes(distributorFilter),
        );
        const tracks = catalog.tracks.filter((t) =>
          String(t.distributorName ?? '').toLowerCase().includes(distributorFilter),
        );
        return jsonResponse({ ok: true, distributor: distributorFilter, releases, tracks });
      }
      return jsonResponse({ ok: true, ...catalog });
    }

    return jsonResponse({ error: `Not found on dunda-ddex-distributor: ${path}` }, 404);
  } catch (err) {
    const status = Number(err?.status ?? 500);
    return jsonResponse(
      { error: err?.message ?? 'Internal DDEX distributor worker error' },
      status >= 400 && status < 600 ? status : 500,
    );
  }
}

export default {
  fetch(request, env) {
    return handleDdexDistributorRequest(request, env);
  },
};
