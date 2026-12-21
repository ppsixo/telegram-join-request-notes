// Linked by the Telegram-iOS Bazel host only. SwiftUI handles placement;
// Telegram handles drawing, touch tracking, feedback, and progress.
#if TELEGRAM_COMPONENTS
import UIKit
import SwiftUI
import Display
import AsyncDisplayKit
import ComponentFlow
import ComponentDisplayAdapters
import TelegramPresentationData
import PresentationDataUtils
import BundleIconComponent
import GlassBarButtonComponent
import ButtonComponent
import SolidRoundedButtonNode

// Use the close control from ProxyServerPreviewScreen in this concept.
// GlassBarButtonComponent supplies the entire interactive surface.
struct InviteCloseButton: UIViewRepresentable {
    let action: () -> Void

    func makeUIView(context: Context) -> Host { Host(frame: .zero) }

    func updateUIView(_ host: Host, context: Context) {
        host.action = action
        host.setNeedsLayout()
    }

    final class Host: UIView {
        private let component = ComponentView<Empty>()
        var action: (() -> Void)?

        override func layoutSubviews() {
            super.layoutSubviews()
            let size = CGSize(width: 44, height: 44)
            let theme = defaultPresentationTheme
            let icon = BundleIconComponent(
                name: "Navigation/Close", tintColor: theme.chat.inputPanel.panelControlColor
            )
            let control = GlassBarButtonComponent(
                size: size, backgroundColor: nil,
                isDark: theme.overallDarkAppearance, state: .glass,
                component: AnyComponentWithIdentity(id: "close", component: AnyComponent(icon)),
                action: { [weak self] _ in self?.action?() }
            )
            let measured = component.update(
                transition: .immediate, component: AnyComponent(control),
                environment: {}, containerSize: size
            )
            guard let hosted = component.view else { return }
            if hosted.superview !== self { addSubview(hosted) }
            hosted.accessibilityLabel = "Close"
            hosted.frame = CGRect(origin: .zero, size: measured)
        }
    }
}

struct RequestButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        JoinControl(title: title, action: action)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
    }
}

private struct JoinControl: UIViewRepresentable {
    let title: String
    let action: () -> Void

    func makeUIView(context: Context) -> Host { Host(frame: .zero) }

    func updateUIView(_ host: Host, context: Context) {
        host.title = title
        host.action = action
        host.setNeedsLayout()
    }

    final class Host: UIView {
        private let component = ComponentView<Empty>()
        private var submitting = false
        var title = ""
        var action: (() -> Void)?

        override func layoutSubviews() {
            super.layoutSubviews()
            guard bounds.width > 26 else { return }
            // Same style and theme inputs as JoinLinkPreviewPeerContentNode.
            let palette = defaultPresentationTheme.list.itemCheckColors
            let label = ButtonTextContentComponent(
                text: title, badge: 0, textColor: palette.foregroundColor,
                badgeBackground: palette.foregroundColor, badgeForeground: palette.fillColor
            )
            let control = ButtonComponent(
                background: .init(
                    style: .glass, color: palette.fillColor,
                    foreground: palette.foregroundColor,
                    pressedColor: palette.fillColor.withMultipliedAlpha(0.9)
                ),
                content: AnyComponentWithIdentity(
                    id: AnyHashable(0), component: AnyComponent(label)
                ),
                isEnabled: true,
                displaysProgress: submitting,
                action: { [weak self] in self?.submit() }
            )
            let size = component.update(
                transition: .immediate,
                component: AnyComponent(control),
                environment: {},
                containerSize: CGSize(width: bounds.width, height: 52)
            )
            guard let hosted = component.view else { return }
            if hosted.superview !== self { addSubview(hosted) }
            hosted.frame = CGRect(origin: .zero, size: size)
        }

        private func submit() {
            guard !submitting else { return }
            submitting = true
            setNeedsLayout()
            action?()
        }
    }
}

struct ApproveButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        // ItemListInviteRequestItem measures the label with a semibold
        // 15-point font, then adds twelve points per side.
        let width = (title as NSString).size(withAttributes: [
            .font: Display.Font.semibold(15)
        ]).width
        return AddControl(title: title, action: action)
            .frame(width: ceil(width) + 24, height: 32)
    }
}

private struct AddControl: UIViewRepresentable {
    let title: String
    let action: () -> Void

    func makeUIView(context: Context) -> Host { Host(frame: .zero) }

    func updateUIView(_ host: Host, context: Context) {
        host.node.title = title
        host.node.pressed = action
        host.setNeedsLayout()
    }

    final class Host: UIView {
        // The real member request row uses the solid node's default
        // appearance. Its built-in highlight handler owns press feedback.
        let node = SolidRoundedButtonNode(
            theme: SolidRoundedButtonTheme(theme: defaultPresentationTheme),
            fontSize: 15, height: 32, cornerRadius: 16
        )

        override init(frame: CGRect) {
            super.init(frame: frame)
            addSubview(node.view)
        }

        required init?(coder: NSCoder) { return nil }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard bounds.width > 0 else { return }
            let height = node.updateLayout(width: bounds.width, transition: .immediate)
            node.frame = CGRect(x: 0, y: 0, width: bounds.width, height: height)
        }
    }
}
#endif
