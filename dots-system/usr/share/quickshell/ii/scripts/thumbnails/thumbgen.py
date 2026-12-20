#!/usr/bin/python3
"""Create freedesktop thumbnails (~/.cache/thumbnails) for the files in a folder.

Prints one line per file, which the shell reads for its progress bar:
    PROGRESS <done>/<total> FILE <path>

Based on https://github.com/difference-engine/thumbnail-generator-ubuntu (MIT License).
"""
import argparse
import os
import sys
from pathlib import Path

# Local files only: don't load GVfs network backends
os.environ["GIO_USE_VFS"] = "local"
import gi

gi.require_version("GnomeDesktop", "4.0")
from gi.repository import Gio, GLib, GnomeDesktop  # noqa: E402

SIZES = {
    "normal": GnomeDesktop.DesktopThumbnailSize.NORMAL,
    "large": GnomeDesktop.DesktopThumbnailSize.LARGE,
    "x-large": GnomeDesktop.DesktopThumbnailSize.XLARGE,
    "xx-large": GnomeDesktop.DesktopThumbnailSize.XXLARGE,
}


def make_thumbnail(factory, path: Path) -> None:
    """Create a thumbnail for path unless a fresh one exists or none can be made."""
    mtime = int(path.stat().st_mtime)
    f = Gio.File.new_for_path(str(path))
    uri = f.get_uri()
    mime_type = f.query_info("standard::content-type", Gio.FileQueryInfoFlags.NONE, None).get_content_type()

    if factory.lookup(uri, mtime) is not None:
        return
    if not factory.can_thumbnail(uri, mime_type, mtime):
        return
    try:
        thumbnail = factory.generate_thumbnail(uri, mime_type)
    except GLib.Error as e:
        print(f"thumbgen: {path}: {e.message}", file=sys.stderr)
        return
    if thumbnail is not None:
        factory.save_thumbnail(thumbnail, uri, mtime)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("-s", "--size", choices=SIZES, default="normal", help="thumbnail size")
    parser.add_argument("-d", "--dir", required=True, type=Path, help="folder with the files to thumbnail")
    args = parser.parse_args()

    if not args.dir.is_dir():
        parser.error(f"{args.dir} is not a folder")

    factory = GnomeDesktop.DesktopThumbnailFactory.new(SIZES[args.size])
    files = sorted(p for p in args.dir.iterdir() if p.is_file())
    for done, path in enumerate(files, start=1):
        make_thumbnail(factory, path)
        print(f"PROGRESS {done}/{len(files)} FILE {path}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
