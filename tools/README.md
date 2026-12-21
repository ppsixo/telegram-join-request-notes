# Rebuilding the control previews

On macOS with Swift and the Command Line Tools installed, run the following from the demo repository root. Supply a local [Telegram-iOS 13.5 checkout](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f).

```sh
python3 tools/compile.py /path/to/Telegram-iOS --out .build/previews
```

Omit `--out .build/previews` to replace the seven PNGs in `art/`. The exporter reads local files only. It checks every input against the Git blob IDs in [manifest.json](manifest.json) before compiling. It resolves the line ranges in [Core.swift.in](Core.swift.in) inside a temporary directory.

The macOS adapter runs the selected day-theme drawing code with AppKit, QuartzCore and Core Graphics. It substitutes small view and transition adapters for UIKit. The [iOS host](../telegram/) links the complete controls.

| File | Source and use |
| --- | --- |
| `close.png` | Telegram’s 30-point `Navigation/Close` PDF as a template. The standalone app places it on an interactive system glass circle. |
| `glassclose.png` | The same template on a 44-point panel for the browser. Telegram’s `staticGlassAssetChoice` selects `circle-r24`, decoded with `StaticGlassAssetData`. The transparent margins preserve its shadow. |
| `request.png`, `shadow.png` | The invite preview’s 52-point `ButtonComponent` in style `.glass`, with the day palette, rim and shadow. |
| `light.png` | The radial highlight layer from `TouchEffect`. The exporter also reports the scale and spring parameters. |
| `progress.png` | The indefinite progress image, rotated at runtime. |
| `approve.png` | The background from the member request row’s `SolidRoundedButtonNode`. Its title and background dim separately. |

Every preview is at 3× scale. Text, hit testing, progress rotation and touch motion remain separate. Use the same checkout and macOS version when comparing exports because PDF rasterization and PNG encoding can vary across releases.
