load("@build_bazel_rules_apple//apple:ios.bzl", "ios_application")
load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "JoinNotesHost",
    module_name = "JoinNotesHost",
    srcs = [
        "InviteSheet.swift",
        "JoinNotesApp.swift",
        "MemberRequests.swift",
        "Request.swift",
        "TelegramButtons.swift",
    ],
    defines = ["TELEGRAM_COMPONENTS"],
    deps = [
        "//submodules/AsyncDisplayKit",
        "//submodules/ComponentFlow",
        "//submodules/Components/BundleIconComponent",
        "//submodules/Components/ComponentDisplayAdapters",
        "//submodules/Display",
        "//submodules/PresentationDataUtils",
        "//submodules/SolidRoundedButtonNode",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramUI/Components/ButtonComponent",
        "//submodules/TelegramUI/Components/GlassBarButtonComponent",
    ],
)

ios_application(
    name = "JoinNotes",
    bundle_id = "design.dervit.JoinNotes.TelegramHost",
    families = ["iphone"],
    infoplists = ["Info.plist"],
    minimum_os_version = "26.0",
    resources = glob(["Images.xcassets/**"]),
    deps = [":JoinNotesHost"],
)
