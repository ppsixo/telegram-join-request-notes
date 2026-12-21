#!/usr/bin/env python3
"""Stage an isolated simulator app inside an existing Telegram-iOS checkout."""
import argparse
import hashlib
from pathlib import Path
import re
import sys
import tempfile


HOST = Path(__file__).resolve().parent
REVISION = "4334a025cfdfcbf10ed5d98d5f07914797e7c19f"
# Git blob IDs for the pinned widget implementations, theme and callers.
SOURCES = {
    "TelegramUI/Components/GlassBarButtonComponent/Sources/GlassBarButtonComponent.swift":
        "c1a68e181877bc925284b17fcd3d36b6f0ba7ef8",
    "TelegramUI/Components/ProxyServerPreviewScreen/Sources/ProxyServerPreviewScreen.swift":
        "ae5cd541403766892b852f3cd1d01f0f5405117e",
    "Components/BundleIconComponent/Sources/BundleIconComponent.swift":
        "36cc4388f6f862072fd6e4b2cda29a7e29197c0a",
    "TelegramUI/Components/ButtonComponent/Sources/ButtonComponent.swift":
        "911a5c09a0db2527b1116f10aa40693f92d6dfd2",
    "SolidRoundedButtonNode/Sources/SolidRoundedButtonNode.swift":
        "91c3813e3fe80a5801a86510ebc2d5e7db474965",
    "TelegramPresentationData/Sources/DefaultDayPresentationTheme.swift":
        "6723524651fb10736df50167b964063e4a75ae62",
    "PresentationDataUtils/Sources/SolidRoundedButtonNode.swift":
        "0d7d8b9517223b40a08a8fa9b2d4edc09b0d214a",
    "JoinLinkPreviewUI/Sources/JoinLinkPreviewPeerContentNode.swift":
        "ce66ec0773249488ea4b07d98716b6caad74e70d",
    "InviteLinksUI/Sources/ItemListInviteRequestItem.swift":
        "03f6fd1b363a5ab49c3dce5f4a98af63bc51a478",
}


# Keep the asset namespace intact so BundleIconComponent can resolve Navigation/Close.
ICONS = {
    "TelegramUI/Images.xcassets/Contents.json":
        "73c00596a7fca3f3d4bdd64053b69d86745f9e10",
    "TelegramUI/Images.xcassets/Navigation/Contents.json":
        "6e965652df649eb7eefad19280d7b6f10bf088b6",
    "TelegramUI/Images.xcassets/Navigation/Close.imageset/Contents.json":
        "543bd65b23eefdb1156b43d1592be86d72316515",
    "TelegramUI/Images.xcassets/Navigation/Close.imageset/headercross_30.pdf":
        "215dd38459e87829928947ab2e255f3e88c3c1c7",
}


def check_telegram(root):
    assets = {}
    for name, blob_id in {**SOURCES, **ICONS}.items():
        path = root / "submodules" / name
        raw = path.read_bytes()
        header = f"blob {len(raw)}\0".encode("ascii")
        if hashlib.sha1(header + raw).hexdigest() != blob_id:
            raise ValueError(f"{path} differs from Telegram-iOS {REVISION}")
        if name in ICONS:
            assets[name.split("/", 1)[1]] = raw
    for label in re.findall(r'"//(submodules/[^"]+)"', (HOST / "BUILD").read_text()):
        build = (root / label / "BUILD").read_text()
        if f'name = "{Path(label).name}"' not in build or '"//visibility:public"' not in build:
            raise ValueError(f"Missing public Bazel target //{label}")
    return assets


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help="Telegram-iOS source tree")
    parser.add_argument("--app", type=Path, default=HOST.parent / "ios" / "JoinNotes",
                        help="Directory holding the four Join Notes Swift files")
    parser.add_argument("--check", action="store_true", help="Validate inputs without writing")
    args = parser.parse_args()
    root = args.checkout.expanduser().resolve()
    art = check_telegram(root)
    files = [HOST / name for name in ("BUILD", "Info.plist", "TelegramButtons.swift")]
    app = [args.app / (name + ".swift") for name in
           ("InviteSheet", "JoinNotesApp", "MemberRequests", "Request")]
    content = {p.name: p.read_bytes() for p in files + app}
    content.update(art)
    if not all(name in content[file] for name, file in [
        (b"InviteCloseButton(", "InviteSheet.swift"),
        (b"RequestButton(", "InviteSheet.swift"),
        (b"ApproveButton(", "MemberRequests.swift"),
    ]):
        raise ValueError("This app revision lacks the Telegram button hooks.")
    print("Validated all three controls, Navigation/Close, theme, call sites, target labels and demo inputs.")
    if args.check:
        return

    target = root / "JoinNotesDemo"
    if target.exists() or target.is_symlink():
        if target.is_dir() and not target.is_symlink() and all(
            (target / name).is_file() and (target / name).read_bytes() == data
            for name, data in content.items()
        ):
            print(f"{target} already matches. No changes.")
            return
        raise ValueError(f"Refusing to overwrite an existing path at {target}.")
    with tempfile.TemporaryDirectory(dir=root, prefix=".join-notes-") as temp:
        stage = Path(temp) / target.name
        stage.mkdir()
        for name, data in content.items():
            (stage / name).parent.mkdir(parents=True, exist_ok=True)
            (stage / name).write_bytes(data)
        stage.rename(target)
    print(f"Installed {target}. Build //JoinNotesDemo:JoinNotes from the Telegram-iOS root.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(str(error))
