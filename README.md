# Join Request Notes

Give a private channel’s admins a little context when you ask to join. A note can be as short as “I’d love to join the next photo walk.”

An independent Telegram design study by [@dervit](https://t.me/dervit). Both demos run locally and simulate the applicant and admin on one device. There’s no Telegram login, server or real membership change.

## Try it in a browser

[Download the source ZIP](https://github.com/ppsixo/telegram-join-request-notes/archive/refs/heads/main.zip), extract it and open [web/index.html](web/index.html). No install or build step is required.

1. In the **Golden Hour** invite, tap **Add a Note** and type a message of up to 120 characters. You can also leave it blank.
2. Tap **Request to Join Channel**. After the confirmation, the demo switches to the admin’s **Member Requests** screen.
3. Read the note alongside the request. Choose **Add to Channel** or **Dismiss**, then try the other path with an empty note.

## Run the iPhone app

Open [ios/JoinNotes.xcodeproj](ios/JoinNotes.xcodeproj) in Xcode 26 or newer. Select the shared **JoinNotes** scheme and an iPhone simulator running iOS 26 or newer. Press Run. For a physical device, choose your development team under Signing & Capabilities.

The SwiftUI app uses system Liquid Glass controls and the iOS keyboard. The browser demo recreates the interaction in CSS and JavaScript. Both use sample artwork in place of personal media. The published code excludes photos, recordings and the rendered film.

## Explore the source

| File | What it handles |
| --- | --- |
| [InviteSheet.swift](ios/JoinNotes/InviteSheet.swift) | Optional note, glass transitions and keyboard focus |
| [Request.swift](ios/JoinNotes/Request.swift) | Character limit, blank notes and request states |
| [MemberRequests.swift](ios/JoinNotes/MemberRequests.swift) | Admin review and decisions |
| [JoinNotesApp.swift](ios/JoinNotes/JoinNotesApp.swift) | Conversation, invite and switching roles |
| [app.js](web/app.js) | Browser interactions, search and replay |
| [style.css](web/style.css) | Layout, controls and motion |

The iOS review screen uses an SF Symbol by default. To use your own animation, add a 3072 × 3840 image named `Requests.png` to the app target. The optional player reads 180 square frames in row order, 12 per row, at 60 fps. It respects Reduce Motion.

### Check the request logic

Run the following from the repository root with Swift installed.

```sh
swiftc ios/JoinNotes/Request.swift tests/main.swift -o .request-tests
./.request-tests
```

The test covers blank input, trimming, repeated submissions, emoji and both admin decisions. The iOS project has been checked for Swift syntax and project structure. A full Xcode build and device test are still unverified.

## License

The original demo code is available under the [MIT License](LICENSE). This project is independent of Telegram.
