#!/usr/bin/env python3
"""Puts the films of demo-library/ in the daemon's database, until the library scan exists.

Run the daemon once first, so that it creates the database and its schema.
"""

import argparse
import os
import sqlite3
import sys
from pathlib import Path

MOVIES = Path(__file__).resolve().parent.parent / "demo-library" / "movies"

# File name, title, year, duration in seconds.
FILMS = [
    ("Elephants.Dream.2006.480p.WEB-DL.H264-DEMO.mov", "Elephants Dream", 2006, 658),
    ("big_buck_bunny_360p_final(2).m4v", "Big Buck Bunny", 2008, 596),
    ("SINTEL - 2010 - 720p [BluRay] x264.mkv", "Sintel", 2010, 888),
    ("ToS_2012_720p.mov", "Tears of Steel", 2012, 734),
    ("caminandes_2_gran_dillama.mp4", "Caminandes: Gran Dillama", 2013, 146),
]


def default_data_dir() -> Path:
    """The daemon's default data directory."""
    if sys.platform == "win32":
        return Path(os.environ["APPDATA"]) / "copycast" / "CopyCast" / "data"
    if sys.platform == "darwin":
        return Path.home() / "Library" / "Application Support" / "org.copycast.CopyCast"
    base = os.environ.get("XDG_DATA_HOME") or Path.home() / ".local" / "share"
    return Path(base) / "copycast"


def seed(database: sqlite3.Connection, movies: Path) -> int:
    """Adds the films present on disk. Running it again changes nothing."""
    uri = str(movies)
    row = database.execute(
        "SELECT id FROM sources WHERE kind = 'local' AND uri = ?", (uri,)
    ).fetchone()
    source = row[0] if row else database.execute(
        "INSERT INTO sources (kind, name, uri) VALUES ('local', 'Demo library', ?)", (uri,)
    ).lastrowid

    added = 0
    for filename, title, year, seconds in FILMS:
        if not (movies / filename).is_file():
            print(f"missing, skipped: {filename}", file=sys.stderr)
            continue
        added += database.execute(
            "INSERT OR IGNORE INTO media_items (source_id, kind, title, year, duration_ms, path) "
            "VALUES (?, 'movie', ?, ?, ?, ?)",
            (source, title, year, seconds * 1000, filename),
        ).rowcount
    return added


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--data-dir",
        type=Path,
        default=os.environ.get("COPYCAST_DATA_DIR") or default_data_dir(),
        help="the daemon's data directory",
    )
    path = Path(parser.parse_args().data_dir) / "copycast.db"
    if not path.is_file():
        sys.exit(f"no database at {path}: start the daemon once first")

    database = sqlite3.connect(path)
    with database:
        added = seed(database, MOVIES)
    database.close()
    print(f"{added} film(s) added to {path}")


if __name__ == "__main__":
    main()
