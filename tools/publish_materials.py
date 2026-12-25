#!/usr/bin/env python3
"""Puts a course's files on materials.seishub.dev/files. Needs Python 3.8+ and rclone with the remote "r2".

    python publish_materials.py "C:\\Users\\Me\\Downloads\\M3" m3 "Mathematics 3"
    python publish_materials.py "C:\\Users\\Me\\Downloads\\M3" m3              later: the title is remembered
    python publish_materials.py "…" m3 --dry-run                             only shows what would change

It uploads new and changed files, makes one zip for the whole course and one for each main folder (only those that
changed), and writes the list that the site shows. The bucket then matches the folder: a file you deleted in the
folder is deleted online too, after you confirm it.

Left out: folders starting with "_" or ending with "(other course)", and system files.
Photos: the place where a photo was taken is removed from the photo itself (the picture stays the same).
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import zipfile
from datetime import datetime, timezone
from pathlib import Path

JUNK = {"thumbs.db", "desktop.ini", ".ds_store"}
#: Already compressed: packing them again only costs time.
STORED = {".jpg", ".jpeg", ".png", ".webp", ".gif", ".pdf", ".zip", ".docx", ".pptx", ".xlsx", ".odt", ".mp4", ".7z", ".rar"}
COURSE = re.compile(r"^[a-z0-9][a-z0-9-]{0,39}$")


def mb(n):
    return f"{n / 1024 / 1024:.1f} MB"


def stop(text):
    sys.exit(f"Stopped: {text}")


class Bucket:
    def __init__(self, target):
        self.target = target.rstrip("/")
        self.exe = shutil.which("rclone") or stop("rclone isn't installed (winget install Rclone.Rclone, then a new terminal).")

    def run(self, *args, missing_ok=False, show=False):
        done = subprocess.run([self.exe, *args], stdout=None if show else subprocess.PIPE, stderr=None if show else subprocess.PIPE)
        if done.returncode == 0:
            return b"" if show else done.stdout
        if missing_ok and done.returncode in (3, 4):  # rclone: directory or file not found
            return None
        error = "" if show else done.stderr.decode("utf-8", "replace").strip()[-1500:]
        stop(f"rclone couldn't do it.\n{error}\nNothing is half-published: run the same command again.")

    def files(self, folder):
        """path → (size, md5 or None) of everything in a folder of the bucket."""
        text = self.run("lsjson", "-R", "--files-only", "--hash", "--no-modtime", "--no-mimetype", f"{self.target}/{folder}", missing_ok=True)
        return {f["Path"]: (f["Size"], (f.get("Hashes") or {}).get("md5")) for f in json.loads(text or b"[]")}

    def read(self, path):
        text = self.run("cat", f"{self.target}/{path}", missing_ok=True)
        return json.loads(text) if text else None

    def put(self, local, path, show=False):
        self.run("copyto", str(local), f"{self.target}/{path}", *(["--progress"] if show else []), "--ignore-times", show=show)

    def put_json(self, value, path):
        with tempfile.TemporaryDirectory() as tmp:
            file = Path(tmp) / "list.json"
            file.write_text(json.dumps(value, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
            self.put(file, path)

    def _with_list(self, command, source, target, paths):
        with tempfile.TemporaryDirectory() as tmp:
            names = Path(tmp) / "files.txt"
            names.write_text("\n".join(paths) + "\n", encoding="utf-8", newline="\n") if sys.version_info >= (3, 10) else names.write_bytes(("\n".join(paths) + "\n").encode("utf-8"))
            self.run(command, source, *([target] if target else []), "--files-from-raw", str(names), "--progress", "--ignore-times", show=True)

    def upload(self, root, folder, paths):
        self._with_list("copy", str(root), f"{self.target}/{folder}", paths)

    def delete(self, folder, paths):
        self._with_list("delete", f"{self.target}/{folder}", None, paths)


def forget_place(path):
    """Empties the GPS part of a JPEG's Exif data, in place. True if there was a position in it."""
    with open(path, "r+b") as f:
        if f.read(2) != b"\xff\xd8":
            return False
        while True:
            head = f.read(4)
            if len(head) < 4 or head[0] != 0xFF or head[1] in (0xDA, 0xD9):
                return False
            length = struct.unpack(">H", head[2:])[0]
            start = f.tell()
            if head[1] == 0xE1 and f.read(6) == b"Exif\0\0":
                break
            f.seek(start + length - 2)
        base = f.tell()
        data = bytearray(f.read(length - 8))
        order = {b"II": "<", b"MM": ">"}.get(bytes(data[:2]))
        if not order:
            return False
        try:
            first = struct.unpack_from(order + "I", data, 4)[0]
            for i in range(struct.unpack_from(order + "H", data, first)[0]):
                entry = first + 2 + 12 * i
                if struct.unpack_from(order + "H", data, entry)[0] != 0x8825:
                    continue
                gps = struct.unpack_from(order + "I", data, entry + 8)[0]
                count = struct.unpack_from(order + "H", data, gps)[0]
                if count == 0:
                    return False
                for k in range(count):
                    e = gps + 2 + 12 * k
                    kind, n = struct.unpack_from(order + "HI", data, e + 2)
                    size = {1: 1, 2: 1, 3: 2, 4: 4, 5: 8, 7: 1, 9: 4, 10: 8}.get(kind, 1) * n
                    if size > 4:
                        at = struct.unpack_from(order + "I", data, e + 8)[0]
                        if at + size > len(data):
                            continue
                        data[at:at + size] = bytes(size)
                    data[e:e + 12] = bytes(12)
                struct.pack_into(order + "H", data, gps, 0)
                f.seek(base)
                f.write(data)
                return True
        except struct.error:
            return False
    return False


def scan(root):
    """path → size, sorted the way people sort: 2 before 10."""
    found = {}
    for folder, dirs, names in os.walk(root):
        dirs[:] = [d for d in dirs if not d.startswith(("_", ".")) and not d.endswith("(other course)") and not os.path.islink(os.path.join(folder, d))]
        for name in names:
            full = os.path.join(folder, name)
            if name.lower() in JUNK or name.startswith(("~$", ".")) or os.path.islink(full):
                continue
            found[os.path.relpath(full, root).replace(os.sep, "/")] = os.path.getsize(full)
    key = lambda p: [[int(x) if x.isdigit() else x.lower() for x in re.split(r"(\d+)", part)] for part in p.split("/")]
    try:
        order = sorted(found, key=key)
    except TypeError:
        order = sorted(found, key=str.lower)
    return {p: found[p] for p in order}


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def make_zip(root, paths, target, inside):
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for p in paths:
            full = root / p
            t = max(315532800, min(full.stat().st_mtime, 4354819198))  # zip only knows 1980 to 2107
            info = zipfile.ZipInfo(f"{inside}/{p}", time.localtime(t)[:6])
            info.compress_type = zipfile.ZIP_STORED if full.suffix.lower() in STORED else zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            with open(full, "rb") as src, z.open(info, "w", force_zip64=full.stat().st_size > 1 << 31) as dst:
                shutil.copyfileobj(src, dst, 1 << 20)


def file_name(text):
    return re.sub(r'[<>:"/\\|?*\x00-\x1f]', " ", text).strip(" .") or "files"


def ask(question, yes):
    if yes:
        return True
    try:
        return input(f"{question} [y/N] ").strip().lower() in ("y", "yes")
    except EOFError:
        return False


def main():
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("folder")
    parser.add_argument("course", help="short id in small letters, as in the site's address: m3, aps, bs")
    parser.add_argument("title", nargs="?", help='needed the first time: "Mathematics 3"')
    parser.add_argument("--dry-run", action="store_true", help="only show what would change")
    parser.add_argument("--yes", action="store_true", help="don't ask")
    parser.add_argument("--bucket", default="r2:seishub-materials")
    a = parser.parse_args()
    root = Path(a.folder.rstrip('"\\/') or a.folder)
    if not root.is_dir():
        stop(f"no such folder: {root}")
    if not COURSE.match(a.course):
        stop("the course id has only small letters, digits and -, for example m3")
    bucket = Bucket(a.bucket)

    print("Reading the folder…")
    files = scan(root)
    if not files:
        stop("the folder is empty.")
    long_path = next((p for p in files if len(f"{a.course}/{p}".encode()) > 900), None)
    if long_path:
        stop(f"this path is too long: {long_path}")
    print("Comparing with R2…")
    online = bucket.files(a.course)
    old = bucket.read(f"_lists/{a.course}.json") or {}
    index = bucket.read("_lists/index.json") or {"v": 1, "courses": []}
    title = a.title or old.get("title")
    if not title:
        stop('the first time the course needs a title, for example "Mathematics 3" as the last argument.')
    if not a.dry_run:
        placed = [p for p in files if p.lower().endswith((".jpg", ".jpeg")) and forget_place(root / p)]
        if placed:
            print(f"Removed the place from {len(placed)} photos (where they were taken).")
    sums = {p: md5(root / p) for p in files}

    new = [p for p in files if p not in online]
    changed = [p for p in files if p in online and (online[p][0] != files[p] or (online[p][1] and online[p][1] != sums[p]))]
    gone = sorted(p for p in online if p not in files)

    # What each zip should hold; "" is the whole course.
    main_folders = list(dict.fromkeys(p.split("/")[0] for p in files if "/" in p))
    old_zips = {z["folder"]: z for z in old.get("zips", [])}
    zips_online = bucket.files(f"_zips/{a.course}")
    zips, make = [], []
    for folder in ["", *main_folders]:
        paths = [p for p in files if not folder or p.startswith(folder + "/")]
        sig = hashlib.sha256(json.dumps([title, [[p, sums[p]] for p in paths]], ensure_ascii=False).encode()).hexdigest()[:20]
        # The name has the content in it, so a link given out a moment ago keeps working while a new zip goes up.
        key = f"{sig}.zip"
        name = file_name(f"{title} - {folder}" if folder else title) + ".zip"
        before = old_zips.get(folder)
        entry = {"folder": folder, "name": name, "key": f"_zips/{a.course}/{key}", "size": 0, "sig": sig}
        if before and before.get("sig") == sig and zips_online.get(key, (None,))[0] == before["size"]:
            entry["size"] = before["size"]
        else:
            make.append((entry, paths))
        zips.append(entry)

    listing = {"v": 1, "title": title, "files": [[p, n] for p, n in files.items()]}
    same = not (new or changed or gone or make) and old.get("title") == title and old.get("files") == listing["files"]
    print(f"\n{title}: {len(files)} files, {mb(sum(files.values()))}")
    for label, paths in (("new", new), ("changed", changed), ("deleted", gone)):
        if paths:
            print(f"  {label}: {len(paths)}")
            for p in paths[:12]:
                print(f"    {p}")
            if len(paths) > 12:
                print(f"    … and {len(paths) - 12} more")
    if make:
        print(f"  zips to make: {len(make)} of {len(zips)}")
    if same:
        print("Everything is up to date.")
        return
    if a.dry_run:
        print("Only a look (--dry-run): nothing was changed.")
        return
    if gone and not ask(f"{len(gone)} files aren't in your folder any more. Delete them online too?", a.yes):
        stop("nothing was changed.")

    if new or changed:
        print("\nUploading the files…")
        bucket.upload(root, a.course, new + changed)
    with tempfile.TemporaryDirectory() as tmp:
        for i, (entry, paths) in enumerate(make, 1):
            print(f"\nZip {i} of {len(make)}: {entry['name']}")
            target = Path(tmp) / "course.zip"
            make_zip(root, paths, target, file_name(title))
            entry["size"] = target.stat().st_size
            bucket.put(target, entry["key"], show=True)
            target.unlink()

    # The list comes after the files it names, and files disappear only after they left the list.
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    bucket.put_json({**listing, "updated": now, "zips": zips}, f"_lists/{a.course}.json")
    entry = {"id": a.course, "title": title, "files": len(files), "size": sum(files.values()), "updated": now}
    courses = [c for c in index["courses"] if c["id"] != a.course] + [entry]
    bucket.put_json({"v": 1, "courses": sorted(courses, key=lambda c: c["title"].lower())}, "_lists/index.json")
    if gone:
        bucket.delete(a.course, gone)
    unused = [k for k in zips_online if f"_zips/{a.course}/{k}" not in {z["key"] for z in zips}]
    if unused:
        bucket.delete(f"_zips/{a.course}", unused)
    print(f"\nPublished. In about a minute it's on https://materials.seishub.dev/files#{a.course}")


if __name__ == "__main__":
    main()
