#!/usr/bin/env python3
"""
adapted from https://github.com/mixxxdj/mixxx/issues/16436

Write BPM values from the Mixxx library database into audio file tags.

This makes BPM visible in the Mixxx Computer/file-browser view, which reads
tags directly rather than the database. Safe to re-run: skips files that
already have a non-zero BPM tag.

Usage:
    python3 mixxx_bpm_to_tags.py                  # all tracks
    python3 mixxx_bpm_to_tags.py /path/to/folder  # specific folder prefix
"""

import sys
import os
import sqlite3

try:
    from mutagen.flac import FLAC
    from mutagen.id3 import ID3, TBPM, ID3NoHeaderError
    from mutagen.mp4 import MP4
except ImportError:
    print("ERROR: mutagen is required. Install with: pip3 install mutagen --break-system-packages")
    sys.exit(1)

DB = os.path.expanduser(
    "/home/theof/.mixxx/mixxxdb.sqlite"
)

# Default to all USB bota_jake tracks; override via command-line argument
folder_prefix = sys.argv[1] if len(sys.argv) > 1 else "/home/theof/dj"
if not folder_prefix.endswith("%"):
    folder_prefix = folder_prefix.rstrip("/") + "%"


def get_tracks(db_path, prefix):
    conn = sqlite3.connect(db_path)
    cur = conn.cursor()
    cur.execute(
        """
        SELECT l.bpm, tl.location
        FROM library l
        JOIN track_locations tl ON l.location = tl.id
        WHERE l.bpm > 0
          AND tl.location LIKE ?
          AND l.mixxx_deleted = 0
        ORDER BY tl.location
        """,
        (prefix,),
    )
    rows = cur.fetchall()
    conn.close()
    return rows


def write_bpm(path, bpm):
    ext = path.lower().rsplit(".", 1)[-1]
    bpm_str = str(round(bpm, 1))

    if ext == "flac":
        audio = FLAC(path)
        existing = audio.tags.get("bpm", [""])[0] if audio.tags else ""
        if existing and existing != "0":
            return "skip", existing
        audio["bpm"] = bpm_str
        audio.save()
        return "write", bpm_str

    elif ext == "mp3":
        try:
            tags = ID3(path)
        except ID3NoHeaderError:
            tags = ID3()
        existing = str(tags.get("TBPM", ""))
        if existing and existing != "0":
            return "skip", existing
        tags["TBPM"] = TBPM(encoding=3, text=bpm_str)
        tags.save(path)
        return "write", bpm_str

    elif ext in ("m4a", "aac"):
        audio = MP4(path)
        existing = audio.tags.get("tmpo", [0])[0] if audio.tags else 0
        if existing:
            return "skip", str(existing)
        audio["tmpo"] = [round(bpm)]
        audio.save()
        return "write", bpm_str

    elif ext == "wav":
        try:
            tags = ID3(path)
        except ID3NoHeaderError:
            tags = ID3()
        existing = str(tags.get("TBPM", ""))
        if existing and existing != "0":
            return "skip", existing
        tags["TBPM"] = TBPM(encoding=3, text=bpm_str)
        tags.save(path)
        return "write", bpm_str

    else:
        return "unsupported", ext


def main():
    if not os.path.exists(DB):
        print(f"ERROR: Mixxx database not found at {DB}")
        sys.exit(1)

    tracks = get_tracks(DB, folder_prefix)
    print(f"Found {len(tracks)} tracks with BPM > 0 matching '{folder_prefix}'")
    print()

    written = skipped = missing = errors = 0

    for bpm, path in tracks:
        if not os.path.exists(path):
            missing += 1
            print(f"  MISS  {os.path.basename(path)}")
            continue

        try:
            action, detail = write_bpm(path, bpm)
        except Exception as e:
            errors += 1
            print(f"  ERROR  {os.path.basename(path)}: {e}")
            continue

        if action == "write":
            written += 1
            print(f"  WROTE  {detail:>7}  {os.path.basename(path)}")
        elif action == "skip":
            skipped += 1
            print(f"  SKIP  {detail:>7}  {os.path.basename(path)}")
        elif action == "unsupported":
            errors += 1
            print(f"  SKIP   unsupported format ({detail}): {os.path.basename(path)}")

    print()
    print(f"Done: {written} written, {skipped} skipped (had tag), {missing} files missing, {errors} errors")


if __name__ == "__main__":
    main()
