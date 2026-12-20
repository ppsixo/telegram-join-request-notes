import SwiftUI

struct InviteSheet: View {
    let onSubmit: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft = ""
    @State private var writing = false
    @State private var detent = PresentationDetent.height(486)
    @FocusState private var focused: Bool
    @Namespace private var glass

    var body: some View {
        ScrollView {
            VStack(spacing: 17) {
                VStack(spacing: 6) {
                    Portrait(kind: .channel, size: writing ? 70 : 100)
                        .padding(.bottom, 3)
                    Text("Golden Hour").font(.title2.weight(.semibold))
                    Text("248 subscribers")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .overlay(alignment: .topTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.body.weight(.medium))
                            .frame(minWidth: 26, minHeight: 34)
                    }
                    .buttonStyle(.glass).buttonBorderShape(.circle)
                    .accessibilityLabel("Close")
                }
                Text("Film photography and weekend walks.")
                    .font(.body).multilineTextAlignment(.center)

                GlassEffectContainer(spacing: 8) {
                    VStack(spacing: 16) {
                        if writing {
                            editor
                                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 22))
                                .glassEffectID("note", in: glass)
                        } else {
                            Button(action: startWriting) {
                                HStack {
                                    Label("Add a Note", systemImage: "square.and.pencil")
                                        .foregroundStyle(.blue)
                                    Spacer()
                                    Text("Optional").foregroundStyle(.secondary).font(.subheadline)
                                }
                                .padding(.horizontal, 18)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .contentShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive(), in: Capsule())
                            .glassEffectID("note", in: glass)
                        }
                        Button { onSubmit(draft) } label: {
                            Text("Request to Join Channel")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 32)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                    }
                }
                Text("Only channel admins can see your note.\nThey’ll review your request to join.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18).padding(.top, 29).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .presentationDetents([.height(486), .large], selection: $detent)
        .presentationDragIndicator(.visible)
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack { Spacer()
                    Button("Done") { focused = false }
                }
            }
        }
    }

    private func startWriting() {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.36, bounce: 0.12)) {
            writing = true
            detent = .large
        }
    }

    private var editor: some View {
        VStack(spacing: 9) {
            HStack {
                Label("Note to Admins", systemImage: "square.and.pencil")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.blue)
                Spacer()
                Text("\(draft.count)/\(Request.characterLimit)")
                    .font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
            }
            TextField("Why would you like to join?", text: $draft, axis: .vertical)
                .lineLimit(2...5)
                .focused($focused)
                .onAppear { focused = true }
                .onChange(of: draft) { _, value in
                    if value.count > Request.characterLimit {
                        draft = Request.clipped(value)
                    }
                }
        }
        .padding(16)
    }
}
