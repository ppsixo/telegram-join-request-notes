# Join Request Notes

Give a private channel’s admins a little context when you ask to join. A note can be as short as “I’d love to join the next photo walk.”

An independent Telegram design study by [@dervit](https://t.me/dervit). The demo switches between the applicant and the admin on one device. It runs locally, with no login, backend or real membership change. Public examples use sample portraits. Personal photos, recordings and the film stay outside the repository.

## Try it in a browser

[Download the source ZIP](https://github.com/ppsixo/telegram-join-request-notes/archive/refs/heads/main.zip), extract it and open [web/index.html](web/index.html). Keep the adjacent `art` folder in place.

1. Hold the glass **Close** button and drag away before releasing to cancel. Tap to dismiss, then reopen the invite from the chat.
2. Tap **Add a Note** and type up to 120 characters. You can also send a request without a note.
3. Tap **Request to Join Channel**. After confirmation the demo switches to **Member Requests**.
4. Read the note alongside the request. Choose **Add to Channel** or **Dismiss** and try the other path.

## Choose a build

| Target | Controls |
| --- | --- |
| [Telegram-iOS host](telegram/README.md) | Links Telegram’s own `GlassBarButtonComponent`, `ButtonComponent` and `SolidRoundedButtonNode`. Requires a configured Telegram-iOS source tree. |
| [Standalone Xcode project](ios/JoinNotes.xcodeproj) | Uses the system’s interactive Liquid Glass for Close and the note field. The two blue controls use rendered Telegram layers, with touch handling in UIKit. |
| [Browser preview](web/index.html) | Uses the exported controls, CSS backdrop filters and JavaScript for the touch motion. |

The reference is [Telegram-iOS 13.5, revision 4334a02](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f). The invite adopts the glass close control from Telegram’s proxy preview. Its 44-point circle sits 16 points from the top and leading edges. The standard invite in this revision uses a different close control. The optional note and its admin presentation are the proposed feature.

For the standalone app, open the project in Xcode 26 or newer. Select the shared **JoinNotes** scheme and an iPhone simulator running iOS 26 or newer. The review screen uses an SF Symbol by default. An optional 3072 × 3840 image named `Requests.png` in the app target supplies 180 square frames in row order, 12 per row, at 60 fps.

## Source and verification

- [TelegramButtons.swift](telegram/TelegramButtons.swift) connects the original components to SwiftUI.
- [InviteSheet.swift](ios/JoinNotes/InviteSheet.swift) handles the note, keyboard and glass transitions.
- [MemberRequests.swift](ios/JoinNotes/MemberRequests.swift) shows the admin’s review and decision.
- [Standalone.swift](ios/JoinNotes/Standalone.swift) handles independent iOS preview controls.
- [app.js](web/app.js) handles the browser flow, including composition, search, press and drag.
- [Control export](tools/README.md) documents how to reproduce the included previews using Swift on macOS.

Run these checks from the repository root. The Swift test covers blank input, trimming, repeated submissions, emoji and both admin decisions.

```sh
swiftc ios/JoinNotes/Request.swift tests/main.swift -o .request-tests
./.request-tests
```

For the browser check, run `node tests/browser.cjs` with Playwright and its Chromium browser installed. It exercises the offline page, including canceling a drag and sending requests with and without a note.

Swift source parsing, project structure, the installer and the macOS export were checked locally. A full Xcode or Bazel build and testing on an iPhone remain unverified.

## License

The [MIT License](LICENSE) covers original demo code. Telegram components and their rendered resources retain their upstream rights. See the [Telegram-iOS repository](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f) and the [source manifest](tools/manifest.json) for provenance.
