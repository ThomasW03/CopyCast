-- Series, albums and podcasts, and the place of each media item in them.

CREATE TABLE collections (
    id          INTEGER PRIMARY KEY,
    kind        TEXT    NOT NULL CHECK (kind IN ('series', 'album', 'podcast')),
    title       TEXT    NOT NULL,
    subtitle    TEXT,
    year        INTEGER,
    poster_path TEXT
);

ALTER TABLE media_items ADD COLUMN collection_id INTEGER REFERENCES collections (id) ON DELETE SET NULL;
ALTER TABLE media_items ADD COLUMN season INTEGER;
ALTER TABLE media_items ADD COLUMN number INTEGER;
ALTER TABLE media_items ADD COLUMN artist TEXT;

CREATE INDEX media_items_collection ON media_items (collection_id);
