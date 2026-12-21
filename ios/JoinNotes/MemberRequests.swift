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
                .foregroundStyle(DayPalette.accent)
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
    @State private var searching = false
    @State private var query = ""
    @State private var confirmation = false
    @FocusState private var focused: Bool

    var body: some View {
        Group {
            if request.phase == .pending {
                pending
            } else {
                empty
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DayPalette.grouped.ignoresSafeArea())
        .navigationTitle("Member Requests")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if request.phase == .pending {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        searching.toggle()
                        query = ""
                    } label: {
                        Image(systemName: searching ? "xmark" : "magnifyingglass")
                    }
                    .accessibilityLabel(searching ? "Close search" : "Search Join Requests")
                }
            }
        }
    }

    private var matches: Bool {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return term.isEmpty || "dervit".localizedCaseInsensitiveContains(term)
            || (request.message ?? "").localizedCaseInsensitiveContains(term)
    }

    private var pending: some View {
        ScrollView {
            VStack(spacing: 0) {
                if searching {
                    TextField("Search Join Requests", text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .submitLabel(.search)
                        .padding(.horizontal, 15).padding(.vertical, 11)
                        .background(.white, in: Capsule())
                        .padding(.bottom, 22)
                        .onAppear { focused = true }
                } else {
                    QueueSticker().frame(width: 124, height: 124)
                        .accessibilityHidden(true)
                    description
                        .padding(.top, 14)
                        .padding(.bottom, 30)
                }
                if matches {
                    VStack(alignment: .leading, spacing: 9) {
                        Text("1 REQUESTED TO JOIN")
                            .font(.system(size: 13))
                            .foregroundStyle(DayPalette.freeText)
                            .padding(.leading, 16)
                        applicant
                    }
                } else {
                    Text("No Results").font(.headline).foregroundStyle(DayPalette.freeText)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 22)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }

    private var description: some View {
        var line = AttributedString("Some additional links are set up to accept requests to join the channel.")
        if let range = line.range(of: "additional links") {
            line[range].foregroundColor = DayPalette.accent
        }
        return Text(line)
            .foregroundStyle(DayPalette.freeText)
            .font(.system(size: 14))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
    }

    private var empty: some View {
        VStack(spacing: 0) {
            Image(systemName: request.phase == .approved ? "checkmark.circle.fill" : "tray")
                .foregroundStyle(DayPalette.accent)
                .font(.system(size: 66))
                .frame(width: 112, height: 112)
                .accessibilityHidden(true)
            Text("No Member Requests")
                .font(.system(size: 17, weight: .bold))
                .padding(.top, 10)
            Text("You have no pending requests to join the channel.")
                .font(.system(size: 14))
                .padding(.top, 8)
        }
        .foregroundStyle(DayPalette.freeText)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 25)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            VStack(spacing: 16) {
                if confirmation {
                    HStack(spacing: 12) {
                        Portrait(kind: .applicant, size: 38)
                        Text("**dervit** has been added to the channel.")
                            .font(.system(size: 15))
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(.black.opacity(0.78), in: RoundedRectangle(cornerRadius: 23))
                    .padding(.horizontal, 12)
                    .transition(.opacity)
                }
                Button("Try Again", action: reset)
                    .buttonStyle(.plain)
                    .foregroundStyle(DayPalette.accent)
                    .font(.system(size: 17, weight: .semibold))
                    .padding(.vertical, 10)
            }
        }
        .onAppear {
            guard confirmation else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                    confirmation = false
                }
            }
        }
    }

    private var applicant: some View {
        HStack(alignment: .top, spacing: 13) {
            Portrait(kind: .applicant, size: 40)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Text("dervit").font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Text("just now")
                        .font(.system(size: 14))
                        .foregroundStyle(DayPalette.secondary)
                        .padding(.top, 2)
                }
                if let text = request.message {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Note")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(DayPalette.accent)
                        Text(verbatim: text)
                            .font(.system(size: 15))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10).padding(.horizontal, 12)
                    .background(DayPalette.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 7))
                    .overlay(alignment: .leading) {
                        Capsule().fill(DayPalette.accent).frame(width: 3)
                    }
                    .padding(.top, 9)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { actions }.fixedSize(horizontal: true, vertical: false)
                    VStack(alignment: .leading, spacing: 8) { actions }
                }
                .padding(.top, request.message == nil ? 7 : 12)
            }
        }
        .padding(.leading, 9).padding(.trailing, 16)
        .padding(.top, 9).padding(.bottom, 12)
        .background(.white, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private var actions: some View {
        ApproveButton(title: "Add to Channel", action: { decide(true) })
        Button("Dismiss") { decide(false) }
            .buttonStyle(.plain)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(DayPalette.accent)
            .frame(height: 32)
    }

    private func decide(_ approval: Bool) {
        focused = false
        searching = false
        query = ""
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            confirmation = approval
            request.decide(approve: approval)
        }
    }
}
