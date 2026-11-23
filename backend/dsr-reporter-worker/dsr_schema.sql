-- Cloudflare D1 / SQLite Schema for Dunda Monthly Digital Sales Reporting (DSR)
-- Tracks validated streams (>= 30s) per ISRC, Territory (ZM), and SenderDPID

CREATE TABLE IF NOT EXISTS ddex_stream_events (
  event_id TEXT PRIMARY KEY,
  reporting_period TEXT NOT NULL,      -- YYYY-MM (e.g. '2026-10')
  sender_dpid TEXT NOT NULL,           -- Distributor SenderDPID (e.g. PADPIDA2021051401A for Afromail)
  distributor_name TEXT NOT NULL,      -- Afromail, RouteNote, DistroKid, Believe, etc.
  upc TEXT NOT NULL,
  isrc TEXT NOT NULL,
  title TEXT NOT NULL,
  display_artist TEXT NOT NULL,
  territory_code TEXT NOT NULL DEFAULT 'ZM',
  commercial_model TEXT NOT NULL DEFAULT 'SubscriptionModel',
  use_type TEXT NOT NULL DEFAULT 'OnDemandStream',
  stream_duration_seconds INTEGER NOT NULL,
  is_validated INTEGER NOT NULL,       -- 1 when stream_duration_seconds >= 30, else 0
  streamed_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_stream_events_period_dpid
  ON ddex_stream_events(reporting_period, sender_dpid, is_validated);
CREATE INDEX IF NOT EXISTS idx_stream_events_isrc
  ON ddex_stream_events(isrc, territory_code);

CREATE TABLE IF NOT EXISTS ddex_dsr_reports (
  report_id TEXT PRIMARY KEY,
  reporting_period TEXT NOT NULL,      -- YYYY-MM
  sender_dpid TEXT NOT NULL,
  distributor_name TEXT NOT NULL,
  outgoing_path TEXT NOT NULL,         -- /outgoing/{distributor_dpid}/reports/DSR_...tsv
  r2_key TEXT NOT NULL,
  format TEXT NOT NULL DEFAULT 'TSV',
  total_distinct_isrcs INTEGER NOT NULL,
  total_validated_streams INTEGER NOT NULL,
  total_royalty_zmw REAL NOT NULL,
  total_royalty_usd REAL NOT NULL,
  generated_at TEXT NOT NULL,
  UNIQUE(reporting_period, sender_dpid, format)
);
