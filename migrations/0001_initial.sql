-- Throughline · D1 schema v1
-- Apply once in Cloudflare D1 Console. No research data is inserted.
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  display_name TEXT NOT NULL DEFAULT '',
  password_hash TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','disabled')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE TABLE IF NOT EXISTS studies (
  id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  book_index INTEGER NOT NULL CHECK (book_index BETWEEN 0 AND 65),
  title TEXT NOT NULL DEFAULT '',
  passage TEXT NOT NULL DEFAULT '',
  mode TEXT NOT NULL DEFAULT 'Guided' CHECK (mode IN ('Guided','Open')),
  connection_type TEXT NOT NULL DEFAULT 'Exploring',
  question TEXT NOT NULL DEFAULT '',
  setting TEXT NOT NULL DEFAULT '',
  story TEXT NOT NULL DEFAULT '',
  discovery TEXT NOT NULL DEFAULT '',
  evidence TEXT NOT NULL DEFAULT '',
  cross_references TEXT NOT NULL DEFAULT '',
  reflection TEXT NOT NULL DEFAULT '',
  commentary TEXT NOT NULL DEFAULT '',
  private_notes TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE TABLE IF NOT EXISTS sources (
  id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL DEFAULT '',
  authors TEXT NOT NULL DEFAULT '',
  publication_year TEXT NOT NULL DEFAULT '',
  resource_type TEXT NOT NULL DEFAULT 'book',
  journal TEXT NOT NULL DEFAULT '',
  volume TEXT NOT NULL DEFAULT '',
  issue TEXT NOT NULL DEFAULT '',
  pages TEXT NOT NULL DEFAULT '',
  publisher TEXT NOT NULL DEFAULT '',
  edition TEXT NOT NULL DEFAULT '',
  doi TEXT NOT NULL DEFAULT '',
  url TEXT NOT NULL DEFAULT '',
  original_citation TEXT NOT NULL DEFAULT '',
  related_scripture TEXT NOT NULL DEFAULT '',
  research_notes TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE (id, owner_id)
);

CREATE TABLE IF NOT EXISTS study_sources (
  owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  study_id TEXT NOT NULL REFERENCES studies(id) ON DELETE CASCADE,
  source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  annotation TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  PRIMARY KEY (study_id, source_id)
);

CREATE INDEX IF NOT EXISTS idx_studies_owner_book ON studies(owner_id, book_index);
CREATE INDEX IF NOT EXISTS idx_sources_owner_title ON sources(owner_id, title);
CREATE INDEX IF NOT EXISTS idx_study_sources_owner ON study_sources(owner_id, study_id);
CREATE INDEX IF NOT EXISTS idx_study_sources_source ON study_sources(source_id);

-- Ensure a user cannot link a study or source belonging to another user.
CREATE TRIGGER IF NOT EXISTS study_sources_owner_insert
BEFORE INSERT ON study_sources
BEGIN
  SELECT CASE WHEN
    (SELECT owner_id FROM studies WHERE id = NEW.study_id) IS NOT NEW.owner_id OR
    (SELECT owner_id FROM sources WHERE id = NEW.source_id) IS NOT NEW.owner_id
  THEN RAISE(ABORT, 'Study and source must belong to the same owner') END;
END;

CREATE TRIGGER IF NOT EXISTS study_sources_owner_update
BEFORE UPDATE ON study_sources
BEGIN
  SELECT CASE WHEN
    (SELECT owner_id FROM studies WHERE id = NEW.study_id) IS NOT NEW.owner_id OR
    (SELECT owner_id FROM sources WHERE id = NEW.source_id) IS NOT NEW.owner_id
  THEN RAISE(ABORT, 'Study and source must belong to the same owner') END;
END;

CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  applied_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
INSERT OR IGNORE INTO schema_migrations(version) VALUES (1);
