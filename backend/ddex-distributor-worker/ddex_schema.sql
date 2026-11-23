-- Cloudflare D1 / SQLite Schema for Dunda Universal Music Distributor & DDEX ERN Ingestion
-- Keyed by Album UPC (ddex_releases) and Track ISRC (ddex_tracks)

CREATE TABLE IF NOT EXISTS ddex_distributors (
  dpid TEXT PRIMARY KEY,               -- DDEX Party ID (e.g. PADPIDA2013042401U)
  name TEXT NOT NULL,                  -- DistroKid, TuneCore, Believe, ONErpm, CD Baby, etc.
  delivery_protocol TEXT NOT NULL,     -- DDEX-ERN-REST | S3-R2-BATCH | SFTP-BRIDGE
  status TEXT NOT NULL DEFAULT 'ACTIVE',
  last_delivery_at TEXT
);

CREATE TABLE IF NOT EXISTS ddex_releases (
  upc TEXT PRIMARY KEY,
  message_id TEXT,
  ern_version TEXT,
  distributor_dpid TEXT,
  distributor_name TEXT,
  action_type TEXT NOT NULL,           -- NEW_RELEASE | METADATA_UPDATE | TAKEDOWN
  release_type TEXT NOT NULL,          -- Album | Single | EP
  title TEXT NOT NULL,
  primary_artists_json TEXT NOT NULL,  -- JSON array of primary artist names
  featured_artists_json TEXT NOT NULL, -- JSON array of featured artist names
  genre TEXT NOT NULL,
  sub_genre TEXT,
  label_name TEXT,
  release_date TEXT,
  release_start_date TEXT,
  territories_json TEXT NOT NULL,      -- e.g. ["ZM"] or ["Worldwide"]
  allows_zambia INTEGER NOT NULL DEFAULT 1,
  is_worldwide INTEGER NOT NULL DEFAULT 0,
  on_demand_stream INTEGER NOT NULL DEFAULT 1,
  conditional_download INTEGER NOT NULL DEFAULT 0, -- Offline Vault right
  cover_art_r2_key TEXT,
  cover_art_url TEXT,
  raw_xml_r2_key TEXT,
  status TEXT NOT NULL DEFAULT 'LIVE', -- LIVE | SCHEDULED | PURGED
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ddex_tracks (
  isrc TEXT PRIMARY KEY,
  upc TEXT NOT NULL,
  distributor_name TEXT,
  resource_ref TEXT,
  track_number INTEGER NOT NULL DEFAULT 1,
  title TEXT NOT NULL,
  display_artist TEXT NOT NULL,
  primary_artists_json TEXT NOT NULL,
  featured_artists_json TEXT NOT NULL,
  genre TEXT NOT NULL,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  explicit INTEGER NOT NULL DEFAULT 0,
  source_format TEXT,                  -- flac | wav
  stream_128_aac_r2_key TEXT,
  stream_128_opus_r2_key TEXT,
  stream_320_aac_r2_key TEXT,
  stream_320_opus_r2_key TEXT,
  stream_128_aac_url TEXT,
  stream_128_opus_url TEXT,
  stream_320_aac_url TEXT,
  stream_320_opus_url TEXT,
  territories_json TEXT NOT NULL,
  on_demand_stream INTEGER NOT NULL DEFAULT 1,
  conditional_download INTEGER NOT NULL DEFAULT 0,
  release_start_date TEXT,
  status TEXT NOT NULL DEFAULT 'LIVE', -- LIVE | SCHEDULED | PURGED
  updated_at TEXT NOT NULL,
  FOREIGN KEY (upc) REFERENCES ddex_releases(upc)
);

CREATE INDEX IF NOT EXISTS idx_ddex_tracks_upc ON ddex_tracks(upc);
CREATE INDEX IF NOT EXISTS idx_ddex_releases_status ON ddex_releases(status);
CREATE INDEX IF NOT EXISTS idx_ddex_releases_distributor ON ddex_releases(distributor_name);
