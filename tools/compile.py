#!/usr/bin/env python3
"""Build Join Notes' 3x previews on macOS using a pinned Telegram-iOS checkout."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile


TOOLS = Path(__file__).resolve().parent
PREVIEWS = ("request", "shadow", "approve", "light", "progress", "close", "glassclose")


def build(checkout, target, scratch):
    manifest = json.loads((TOOLS / "manifest.json").read_text())
    sources = {}
    for name, filename, oid in manifest["sources"]:
        raw = (checkout / filename).read_bytes()
        header = f"blob {len(raw)}\0".encode("ascii")
        if hashlib.sha1(header + raw).hexdigest() != oid:
            raise ValueError(f"{filename} differs from Telegram-iOS {manifest['commit']}")
        if name.endswith((".bin", ".pdf")):
            (scratch / name).write_bytes(raw)
        elif name.endswith(".swift"):
            sources[Path(name).stem] = raw.decode("utf-8").splitlines()

    def splice(match):
        name, start, end = match.groups()
        lines = sources[name]
        if not 1 <= int(start) <= int(end) <= len(lines):
            raise ValueError(match.group())
        return "\n".join(lines[int(start) - 1:int(end)])

    template = (TOOLS / "Core.swift.in").read_text()
    body = re.sub(r"@@(\w+):(\d+)-(\d+)@@", splice, template)
    if "@@" in body:
        raise ValueError("Unresolved Swift source region")
    # Older compilers lack implicit Double-to-CGFloat conversions.
    body = body.replace("let firstLocation = 0.5", "let firstLocation: CGFloat = 0.5")
    (scratch / "main.swift").write_text(body)
    subprocess.run(["swiftc", "-module-cache-path", str(TOOLS.parent / ".build" / "cache"),
                    "-framework", "AppKit", "-framework", "QuartzCore", "main.swift",
                    "-o", "buttons"], cwd=scratch, check=True)
    subprocess.run(["./buttons"], cwd=scratch, check=True)
    rendered = {name: (scratch / f"{name}.png").read_bytes() for name in PREVIEWS}
    target.mkdir(parents=True, exist_ok=True)
    for name, image in rendered.items():
        (target / f"{name}.png").write_bytes(image)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help="Local Telegram-iOS 13.5 checkout")
    parser.add_argument("--out", type=Path, default=TOOLS.parent / "art")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="join-controls-") as temp:
        build(args.checkout.expanduser(), args.out.expanduser(), Path(temp))
