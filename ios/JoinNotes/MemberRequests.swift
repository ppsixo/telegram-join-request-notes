import SwiftUI
import UIKit

private struct QueueSticker: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let atlas = UIImage(named: "Requests")?.cgImage,
           atlas.width == 3072, atlas.height == 3840 {
            QueueAnimation(atlas: atlas)
        } else {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 76, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.blue)
                .symbolEffect(.pulse, isActive: !reduceMotion)
        }
    }
}

private struct QueueAnimation: UIViewRepresentable {
    let atlas: CGImage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Optional 180-frame local atlas. Each cell has a two-pixel inset.
    private func region(_ index: Int) -> CGRect {
        let x = CGFloat(index % 12) * 256 + 2
        let y = CGFloat(index / 12) * 256 + 2
        return CGRect(x: x / 3072, y: y / 3840, width: 252.0 / 3072.0, height: 252.0 / 3840.0)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.layer.contents = atlas
        view.layer.contentsRect = region(0)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        let key = "queue"
        if reduceMotion {
            uiView.layer.removeAnimation(forKey: key)
        } else if uiView.layer.animation(forKey: key) == nil {
            let loop = CAKeyframeAnimation(keyPath: "contentsRect")
            loop.values = (0..<180).map { NSValue(cgRect: region($0)) }
            loop.calculationMode = .discrete
            loop.duration = 3
            loop.fillMode = .forwards
            loop.isRemovedOnCompletion = false
            uiView.layer.add(loop, forKey: key)
        }
    }
}

struct MemberRequests: View {
    @Binding var request: Request
    let reset: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if request.phase == .pending {
                ScrollView {
                    VStack(spacing: 18) {
                        QueueSticker().frame(width: 124, height: 124)
                            .accessibilityHidden(true)
                        Text("Review requests to join Golden Hour.")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                        VStack(alignment: .leading, spacing: 9) {
                            Text("1 REQUESTED TO JOIN")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.secondary)
                                .padding(.leading, 14)
                            applicant
                        }
                        .padding(.top, 18)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 22)
                }
                .scrollBounceBehavior(.basedOnSize)
            } else {
                VStack(spacing: 14) {
                    Image(systemName: request.phase == .approved ? "checkmark.circle.fill" : "tray")
                        .foregroundStyle(.blue)
                        .font(.system(size: 66))
                    Text("No Member Requests").font(.headline)
                    Text(request.phase == .approved ?
                         "dervit was added to the channel." : "Request dismissed.")
                        .foregroundStyle(.secondary).font(.subheadline)
                    Button("Try Again", action: reset)
                        .buttonStyle(.glassProminent).controlSize(.large).padding(.top)
                }
                .multilineTextAlignment(.center)
                .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Member Requests")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var applicant: some View {
        HStack(alignment: .top, spacing: 11) {
            Portrait(kind: .applicant, size: 40)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("dervit").font(.headline)
                    Spacer()
                    Text("just now").font(.footnote).foregroundStyle(.secondary)
                }
                if let text = request.message {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Note").font(.footnote.weight(.semibold)).foregroundStyle(.blue)
                        Text(verbatim: text)
                            .font(.subheadline).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(11)
                    .background(.blue.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(alignment: .leading) { Capsule().fill(.blue).frame(width: 3) }
                }
                GlassEffectContainer(spacing: 4) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { actions }.fixedSize(horizontal: true, vertical: false)
                        VStack(alignment: .leading) { actions }
                    }
                }
            }
        }
        .padding(15)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 26))
    }

    @ViewBuilder private var actions: some View {
        Button("Add to Channel") { decide(true) }.buttonStyle(.glassProminent)
        Button("Dismiss") { decide(false) }.buttonStyle(.glass)
    }

    private func decide(_ approval: Bool) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.37, bounce: 0.06)) {
            request.decide(approve: approval)
        }
    }
}
