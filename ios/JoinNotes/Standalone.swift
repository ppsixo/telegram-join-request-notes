// This target displays the 3x images rendered from Telegram's controls.
// The separate Telegram-iOS target links the live components instead.
#if !TELEGRAM_COMPONENTS
import SwiftUI
import UIKit

struct InviteCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // The image contains only Telegram's 30-point Navigation/Close glyph.
            Image("close")
                .renderingMode(.template)
                .resizable()
                .frame(width: 30, height: 30)
                .foregroundStyle(.black)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .accessibilityLabel("Close")
    }
}

struct RequestButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        RenderedControl(invite: true, title: title, action: action)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
    }
}

struct ApproveButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        let font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        let width = (title as NSString).size(withAttributes: [.font: font]).width
        return RenderedControl(invite: false, title: title, action: action)
            .frame(width: ceil(width) + 24, height: 32)
    }
}

private struct RenderedControl: UIViewRepresentable {
    let invite: Bool
    let title: String
    let action: () -> Void

    func makeUIView(context: Context) -> RenderedButton {
        RenderedButton(invite: invite)
    }

    func updateUIView(_ view: RenderedButton, context: Context) {
        view.accessibilityLabel = title
        view.label.text = title
        view.action = action
    }
}

private final class RenderedButton: UIControl {
    private let invite: Bool
    private let face = UIImageView()
    private let shadow = UIImageView()
    private let progress = UIImageView()
    private let light = CALayer()
    private var start: CGPoint?
    private var busy = false
    let label = UILabel()
    var action: (() -> Void)?

    init(invite: Bool) {
        self.invite = invite
        super.init(frame: .zero)
        isAccessibilityElement = true
        accessibilityTraits = .button
        isExclusiveTouch = true
        if invite {
            shadow.image = Self.caps("shadow", inset: 74)
            addSubview(shadow)
            // Telegram's highlight is clipped to the inner face.
            light.contents = UIImage(named: "light")?.cgImage
            light.contentsScale = 3
            light.bounds = CGRect(x: 0, y: 0, width: 300, height: 300)
            light.opacity = 0
            face.layer.addSublayer(light)
            face.layer.cornerRadius = 26
            face.clipsToBounds = true
            progress.image = UIImage(named: "progress")
            progress.isHidden = true
        }
        face.image = Self.caps(invite ? "request" : "approve", inset: invite ? 26 : 16)
        addSubview(face)
        label.font = UIFont.systemFont(ofSize: invite ? 17 : 15, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.85
        addSubview(label)
        if invite { addSubview(progress) }
        addTarget(self, action: #selector(activate), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { return nil }

    private static func caps(_ name: String, inset: CGFloat) -> UIImage {
        guard let pixels = UIImage(named: name)?.cgImage else {
            preconditionFailure("Missing Telegram button resource: " + name)
        }
        let source = UIImage(cgImage: pixels, scale: 3, orientation: .up)
        return source.resizableImage(
            withCapInsets: UIEdgeInsets(top: 0, left: inset, bottom: 0, right: inset),
            resizingMode: .stretch
        )
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        face.frame = bounds
        label.frame = bounds.insetBy(dx: 10, dy: 0)
        if invite {
            shadow.frame = bounds.insetBy(dx: -48, dy: -48)
            progress.bounds = CGRect(x: 0, y: 0, width: 22, height: 22)
            progress.center = CGPoint(x: bounds.midX, y: bounds.midY)
        }
    }

    @objc private func activate() {
        guard !busy else { return }
        if invite {
            busy = true
            label.isHidden = true
            progress.isHidden = false
            accessibilityTraits.insert(.notEnabled)
            if !UIAccessibility.isReduceMotionEnabled {
                let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
                rotation.fromValue = 0
                rotation.toValue = 2 * Double.pi
                rotation.duration = 0.5
                rotation.repeatCount = .infinity
                rotation.timingFunction = CAMediaTimingFunction(name: .linear)
                progress.layer.add(rotation, forKey: "progress")
            }
        }
        action?()
    }

    override func accessibilityActivate() -> Bool {
        guard !busy else { return false }
        activate()
        return true
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard !busy, super.beginTracking(touch, with: event) else { return false }
        start = touch.location(in: self)
        if invite { moveLight(touch.location(in: self)) }
        highlight(true)
        return true
    }

    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if invite, let origin = start {
            let location = touch.location(in: self)
            moveLight(location)
            if !UIAccessibility.isReduceMotionEnabled {
                track(CGPoint(x: location.x - origin.x, y: location.y - origin.y))
            }
        }
        return super.continueTracking(touch, with: event)
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        start = nil
        highlight(false)
        super.endTracking(touch, with: event)
    }

    override func cancelTracking(with event: UIEvent?) {
        start = nil
        highlight(false)
        super.cancelTracking(with: event)
    }

    private func moveLight(_ point: CGPoint) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        light.position = point
        CATransaction.commit()
    }

    private func highlight(_ down: Bool) {
        guard invite else {
            // SolidRoundedButtonNode highlights the title and fill separately.
            UIView.animate(withDuration: down ? 0 : 0.2, delay: 0,
                           options: [.allowUserInteraction, .beginFromCurrentState, .curveEaseInOut]) {
                self.face.alpha = down ? 0.55 : 1
                self.label.alpha = down ? 0.55 : 1
            }
            return
        }
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = light.presentation()?.opacity ?? light.opacity
        fade.duration = down ? 0.12 : 0.22
        fade.timingFunction = CAMediaTimingFunction(name: down ? .easeOut : .easeInEaseOut)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        light.opacity = down ? 0.1 : 0
        fade.toValue = light.opacity
        light.add(fade, forKey: "light")
        CATransaction.commit()

        let scale: CGFloat = down && !UIAccessibility.isReduceMotionEnabled ? 1.05 : 1
        let lift = CASpringAnimation(keyPath: "sublayerTransform")
        lift.fromValue = NSValue(caTransform3D: layer.presentation()?.sublayerTransform ?? layer.sublayerTransform)
        lift.mass = down ? 1.36 : 2
        lift.stiffness = down ? 568 : 460
        lift.damping = down ? 39.7 : 21.8
        lift.duration = lift.settlingDuration
        layer.sublayerTransform = CATransform3DMakeScale(scale, scale, 1)
        lift.toValue = NSValue(caTransform3D: layer.sublayerTransform)
        layer.add(lift, forKey: "lift")
    }

    private func track(_ delta: CGPoint) {
        let width = max(1, bounds.width)
        let height = max(1, bounds.height)
        let x = delta.x * height / width
        let length = hypot(x, delta.y)
        let dx = length > 0 ? x / length : 0
        let dy = length > 0 ? delta.y / length : 0
        let k = length / (length + 5 * width)
        let stretch = 1 + 16 * k * abs(abs(dx) - abs(dy)) / height
        let ratio = abs(dx) > abs(dy) ? stretch : 1 / stretch
        var transform = CATransform3DMakeScale(1.05 * ratio, 1.05 / ratio, 1)
        transform.m41 = 24 * dx * k
        transform.m42 = 24 * dy * k
        layer.removeAnimation(forKey: "lift")
        layer.sublayerTransform = transform
    }
}
#endif
