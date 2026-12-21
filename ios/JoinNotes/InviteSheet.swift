import SwiftUI
import UIKit

private struct InvitationBlur: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: .light))
    }

    func updateUIView(_ view: UIVisualEffectView, context: Context) {}
}

struct InviteSheet: View {
    let onSubmit: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft = ""
    @State private var writing = false
    @State private var joining = false
    @State private var detent = PresentationDetent.height(452)
    @FocusState private var focused: Bool
    @Namespace private var glass

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                Text("Film photography and weekend walks.")
                    .font(.system(size: 17))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                    .padding(.top, 18)
                GlassEffectContainer(spacing: 8) {
                    if writing {
                        editor
                            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
                            .glassEffectID("note", in: glass)
                    } else {
                        addNote
                            .glassEffect(.regular.interactive(), in: Capsule())
                            .glassEffectID("note", in: glass)
                    }
                }
                .padding(.vertical, 20)

                RequestButton(title: "Request to Join Channel", action: submit)
                Text(writing
                     ? "Only channel admins can see your note."
                     : "This channel accepts new subscribers only after they are approved by its admins.")
                    .font(.system(size: 15))
                    .foregroundStyle(DayPalette.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 16)
            .padding(.top, 32)
            .padding(.bottom, 14)
        }
        // A shorter keyboard viewport scrolls the controls into view.
        // On larger screens the complete header stays at its original size.
        .defaultScrollAnchor(writing && focused ? .bottom : .top, for: .sizeChanges)
        .overlay(alignment: .topLeading) {
            InviteCloseButton(action: { dismiss() })
                .frame(width: 44, height: 44)
                .padding(.leading, 16)
                .padding(.top, 16)
        }
        .allowsHitTesting(!joining)
        .interactiveDismissDisabled(joining)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .presentationDetents([.height(452), .large], selection: $detent)
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(16)
        .presentationBackground {
            InvitationBlur().overlay(Color.white.opacity(0.8))
        }
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack {
                    Spacer()
                    Button("Done") { focused = false }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 0) {
            Portrait(kind: .channel, size: 100)
            Text("Golden Hour")
                .font(.system(size: 24, weight: .semibold))
                .padding(.top, 10)
            Text("248 subscribers")
                .font(.system(size: 15))
                .foregroundStyle(DayPalette.secondary)
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity)
    }

    private var addNote: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(duration: 0.36, bounce: 0.12)) {
                writing = true
                detent = .large
            }
        } label: {
            HStack(spacing: 10) {
                Label("Add a Note", systemImage: "square.and.pencil")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(DayPalette.accent)
                Spacer()
                Text("Optional")
                    .foregroundStyle(DayPalette.secondary)
                    .font(.system(size: 15))
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Note to Admins", systemImage: "square.and.pencil")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DayPalette.accent)
                Spacer()
                Text("\(draft.count)/\(Request.characterLimit)")
                    .font(.system(size: 13).monospacedDigit())
                    .foregroundStyle(DayPalette.secondary)
            }
            TextField("Why would you like to join?", text: $draft, axis: .vertical)
                .font(.system(size: 17))
                .lineLimit(2...5)
                .focused($focused)
                .onAppear { focused = true }
                .onChange(of: draft) { _, value in
                    if value.count > Request.characterLimit {
                        draft = Request.clipped(value)
                    }
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .frame(minHeight: 90)
    }

    private func submit() {
        guard !joining else { return }
        joining = true
        focused = false
        let text = draft
        // The local flow shows the button's progress state before dismissing.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            onSubmit(text)
        }
    }
}
