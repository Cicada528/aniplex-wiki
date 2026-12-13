-- WikiMini · Cloudflare D1 schema
-- 用法：wrangler d1 execute wikimini --file=schema.sql

CREATE TABLE IF NOT EXISTS entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT UNIQUE,
  title TEXT NOT NULL,
  kind TEXT DEFAULT 'anime',
  summary TEXT DEFAULT '',
  body TEXT DEFAULT '',
  tags TEXT DEFAULT '',
  updated_at INTEGER,
  views INTEGER DEFAULT 0,
  rank INTEGER DEFAULT 0,
  cover TEXT
);

CREATE INDEX IF NOT EXISTS idx_entries_kind ON entries(kind);
CREATE INDEX IF NOT EXISTS idx_entries_slug ON entries(slug);

CREATE TABLE IF NOT EXISTS covers (
  slug TEXT PRIMARY KEY,
  data TEXT NOT NULL
);
