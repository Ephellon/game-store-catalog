#!/usr/bin/env python3
"""Clean game names in the store JSON files, in place.

Passes, applied to every object in every <store>/*.json:
  1. Keys:  strip surrounding whitespace from object keys ("name " -> "name")
  2. Names: strip surrounding whitespace from "name" values
  3. Names: drop trailing junk, repeated until nothing changes:
         INPUT  -> "name": "([^"]+)(?:[&: ]+|\\([&+: ]*\\)|\\[[&+: ]*\\])"
         OUTPUT -> "name": "$1"
     i.e. trailing runs of & : or spaces, and empty () / [] holding only & + : or spaces.
  4. Compacting (all files): rewrite in place as compact JSON -- minified
     separators, one former array element per line, LF line endings, no
     pretty-printing, and no extension change (!.json elements are
     [name, properties] pairs; letter-shard elements are the game objects).
     The $.json metadata file is left alone. With --jsonl, each file is
     instead written as <stem>.jsonl (one value per line, no brackets)
     and the .json is removed.

Files are only rewritten when something changed.
"""
import argparse, fnmatch, json, re, sys
from pathlib import Path

JUNK = re.compile(r"(?:[&: ]+|\([&+: ]*\)|\[[&+: ]*\])$")

def clean_name(name):
    name = name.strip()
    while True:
        cut = JUNK.sub("", name).rstrip()
        if cut == name or not cut:
            return name
        name = cut

def clean(obj, stats):
    if isinstance(obj, list):
        return [clean(x, stats) for x in obj]
    if not isinstance(obj, dict):
        return obj
    out = {}
    for k, v in obj.items():
        key = k.strip() if isinstance(k, str) else k
        if key != k:
            stats["keys"] += 1
        v = clean(v, stats)
        if key == "name" and isinstance(v, str):
            new = clean_name(v)
            if new != v:
                stats["names"] += 1
                v = new
        out[key] = v
    return out

def dump_compact(data):
    if not isinstance(data, list):
        return json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n"
    if not data:
        return "[]\n"
    return "[\n" + ",\n".join(
        json.dumps(item, ensure_ascii=False, separators=(",", ":"))
        for item in data
    ) + "\n]\n"

def dump_lines(data):
    if not isinstance(data, list):
        return json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n"
    return "".join(
        json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n"
        for item in data
    )

def load_file(path, raw):
    """Load a catalog file by content, not by extension.

    Step [1/4] robocopies fresh scraper output (pretty-printed .json)
    into the catalog, so a file's contents may be pretty-printed, a
    compact one-element-per-line array, or (from the transition) one
    JSON value per line. Try, in order: a whole-document parse, one
    value per line,
    bracket-wrapped one-per-line with trailing commas, and concatenated
    JSON values.
    """
    if not raw.strip():
        return []
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        pass
    lines = [line for line in raw.splitlines() if line.strip()]
    try:
        return [json.loads(line) for line in lines]
    except json.JSONDecodeError:
        pass
    stripped = []
    for line in lines:
        s = line.strip()
        if s in ("[", "]"):
            continue
        if s.endswith(","):
            s = s[:-1]
        stripped.append(s)
    try:
        return [json.loads(line) for line in stripped]
    except json.JSONDecodeError:
        pass
    decoder = json.JSONDecoder(strict=False)
    values = []
    idx = 0
    while idx < len(raw):
        while idx < len(raw) and (raw[idx].isspace() or raw[idx] == ","):
            idx += 1
        if idx >= len(raw):
            break
        value, idx = decoder.raw_decode(raw, idx)
        values.append(value)
    return values

def main():
    ap = argparse.ArgumentParser(description="Clean keys and trailing junk from game names in store JSON files")
    ap.add_argument("-r", "--root", default=Path(__file__).resolve().parent, type=Path,
                    help="Catalog folder containing the store folders (default: this script's folder)")
    ap.add_argument("-n", "--dry-run", action="store_true", help="Report changes without writing")
    ap.add_argument("--jsonl", action="store_true",
                    help="Write each file as <stem>.jsonl (one value per line) and remove the .json")
    ap.add_argument("--only", action="append", default=[],
                    help="Only process file matching this catalog-relative path/glob (repeatable), e.g. \"epic/!.json\" or \"epic/*.json\"")
    args = ap.parse_args()

    files = sorted({
        p for pattern in ("*/*.json",) for p in args.root.glob(pattern)
        if not p.parent.name.startswith(".") and p.stem != "$"
    })
    if args.only:
        files = [p for p in files if any(
            fnmatch.fnmatch(p.relative_to(args.root).as_posix(), pat) for pat in args.only
        )]
    total = {"files": 0, "keys": 0, "names": 0, "compacted": 0, "converted": 0, "failed": 0}
    for f in files:
        raw = f.read_text(encoding="utf-8")
        try:
            data = load_file(f, raw)
        except json.JSONDecodeError as e:
            total["failed"] += 1
            print(f"\tSkipping {f.parent.name}/{f.name}: {e}", file=sys.stderr)
            continue
        stats = {"keys": 0, "names": 0}
        cleaned = clean(data, stats)
        if args.jsonl:
            total["files"] += 1
            total["keys"] += stats["keys"]
            total["names"] += stats["names"]
            total["converted"] += 1
            if not args.dry_run:
                f.with_suffix(".jsonl").write_text(dump_lines(cleaned), encoding="utf-8", newline="")
                f.unlink()
            continue
        compact = raw != dump_compact(data)
        if not (stats["keys"] or stats["names"] or compact):
            continue
        out_text = dump_compact(cleaned)
        total["files"] += 1
        total["keys"] += stats["keys"]
        total["names"] += stats["names"]
        if compact:
            total["compacted"] += 1
        if not args.dry_run:
            f.write_text(out_text, encoding="utf-8", newline="")

    verb = "Would clean" if args.dry_run else "Cleaned"
    print(f"\t{verb} {total['names']} names and {total['keys']} keys in {total['files']} of {len(files)} files; compacted {total['compacted']}, converted {total['converted']} to .jsonl")
    if total["failed"]:
        print(f"\tFailed to load {total['failed']} file(s); see Skipping lines above", file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
