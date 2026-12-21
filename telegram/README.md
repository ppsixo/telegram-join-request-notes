# Join Notes with Telegram’s iOS controls

This iPhone simulator target runs the same local sample flow using Telegram’s own button modules. It installs as a separate app with its own bundle identifier. It sends no requests to Telegram.

- **Close** uses [GlassBarButtonComponent](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/GlassBarButtonComponent/Sources/GlassBarButtonComponent.swift#L311-L329) with Telegram’s original `Navigation/Close` template. This design adopts the 44-point glass control from [ProxyServerPreviewScreen](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/ProxyServerPreviewScreen/Sources/ProxyServerPreviewScreen.swift#L241-L259) for the invite. It sits 16 points from the top and leading edges.
- **Request to Join Channel** uses [ButtonComponent](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/ButtonComponent/Sources/ButtonComponent.swift) and its text component. The [invite preview](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/JoinLinkPreviewUI/Sources/JoinLinkPreviewPeerContentNode.swift#L226-L256) selects Telegram’s `.glass` style at 52 points. Telegram implements `.actualGlass` separately.
- **Add to Channel** uses [SolidRoundedButtonNode](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/SolidRoundedButtonNode/Sources/SolidRoundedButtonNode.swift) with the [member request row](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/InviteLinksUI/Sources/ItemListInviteRequestItem.swift#L215) settings. Telegram provides its solid fill, 32-point height, 16-point radius and highlight handling.

[TelegramButtons.swift](TelegramButtons.swift) embeds all three controls in SwiftUI. The [Bazel target](BUILD) defines `TELEGRAM_COMPONENTS` to select this bridge. The controls read Telegram’s default theme.

## Run on a simulator

Use a [Telegram-iOS 13.5 checkout at 4334a02](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f) configured for its normal Bazel simulator builds with Xcode 26 and an iOS 26 simulator. Use the same Bazel executable, build configuration repository and simulator options as your working Telegram-iOS checkout.

From the Join Notes repository root, run the following with the path to your Telegram-iOS checkout.

```sh
python3 telegram/install.py /path/to/Telegram-iOS --check
python3 telegram/install.py /path/to/Telegram-iOS
```

The installer verifies the Git blob IDs of the three controls, their callers, the theme and the icon. It writes one new package, `JoinNotesDemo/`, and leaves the Telegram sources untouched. It reads four shared Swift files from `ios/JoinNotes/` and the original `Navigation/Close` PDF and catalog metadata from the Telegram checkout. The standalone button adapter stays outside this target.

In the Telegram-iOS checkout, select `//JoinNotesDemo:JoinNotes` as the build target. For example, with Telegram’s repository configuration already in your Bazel settings and an Apple silicon simulator, run

```sh
bazel run --ios_multi_cpus=sim_arm64 //JoinNotesDemo:JoinNotes
```

Telegram dependencies stay in their own checkout under their respective licenses. The standalone Xcode project and browser demo are previews. Only this target links the three Telegram controls. Installation, source syntax and target references were checked locally. Building and running the Bazel app on an iOS simulator remain unverified.
