import SwiftUI
import UIKit

@main
struct JoinNotesApp: App {
    var body: some Scene {
        WindowGroup {
            Chat()
                .tint(Color(red: 0.02, green: 0.52, blue: 1.0))
        }
    }
}

struct Portrait: View {
    enum Kind { case channel, lisa, applicant }
    let kind: Kind
    let size: CGFloat

    private var colors: [Color] {
        switch kind {
        case .channel: return [Color(red: 1, green: 0.79, blue: 0.28), .orange, .pink]
        case .lisa: return [.pink, .purple]
        case .applicant: return [.cyan, .blue]
        }
    }

    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
            if kind == .channel {
                Image(systemName: "sunset.fill")
                    .font(.system(size: size * 0.44, weight: .medium))
            } else {
                Text(kind == .lisa ? "L" : "D")
                    .font(.system(size: size * 0.48, weight: .medium))
            }
        }
        .foregroundStyle(.white)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct Chat: View {
    @State private var showInvite = true
    @State private var review = false
    @State private var request = Request()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.90, green: 0.92, blue: 0.65),
                        Color(red: 0.66, green: 0.85, blue: 0.66),
                        Color(red: 0.48, green: 0.77, blue: 0.72)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 9) {
                        Spacer(minLength: 40)
                        Text("Today")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 4)
                            .background(.black.opacity(0.25), in: Capsule())
                            .frame(maxWidth: .infinity)
                        message("How did the film turn out?", mine: false)
                        message("Just got the prints back!", mine: true)
                        message("Come on our next photo walk!", mine: false)
                        invite
                    }
                    .padding(14)
                }
                .defaultScrollAnchor(.bottom, for: .alignment)
            }
            .navigationTitle("Lisa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text("Lisa").font(.headline)
                        Text("online").font(.caption).foregroundStyle(.blue)
                    }
                    .padding(.horizontal, 40).padding(.vertical, 5)
                    .glassEffect(.regular, in: Capsule())
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Portrait(kind: .lisa, size: 36)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if request.phase != .ready {
                    summary.padding(.horizontal, 12).padding(.vertical, 6)
                }
            }
            .sheet(isPresented: $showInvite, onDismiss: presentReviewIfPending) {
                InviteSheet { text in
                    request.submit(text)
                    showInvite = false
                }
            }
            .navigationDestination(isPresented: $review) {
                MemberRequests(request: $request) {
                    review = false
                    request = Request()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        showInvite = true
                    }
                }
            }
        }
    }

    private func presentReviewIfPending() {
        guard request.phase == .pending else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            if request.phase == .pending && !review { review = true }
        }
    }

    private func message(_ text: String, mine: Bool) -> some View {
        Text(text)
            .foregroundStyle(.black)
            .padding(.horizontal, 13).padding(.vertical, 9)
            .background(mine ? Color(red: 0.88, green: 1.0, blue: 0.79) : Color.white,
                        in: RoundedRectangle(cornerRadius: 18))
            .frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading)
    }

    private var invite: some View {
        Button {
            if request.phase == .ready { showInvite = true }
            else { review = true }
        } label: {
            VStack(spacing: 10) {
                HStack(spacing: 9) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Telegram").font(.subheadline.weight(.semibold)).foregroundStyle(.blue)
                        Text("Golden Hour").font(.headline)
                        Text("Private Channel").font(.subheadline)
                        Text("248 subscribers").font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Portrait(kind: .channel, size: 70)
                }
                .padding(11)
                .background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                .overlay(alignment: .leading) { Capsule().fill(.blue).frame(width: 3) }
                Divider()
                Text(request.phase == .ready ? "VIEW CHANNEL" : "VIEW REQUEST")
                    .foregroundStyle(.blue).font(.subheadline.weight(.semibold))
            }
            .padding(11)
            .frame(maxWidth: 330)
            .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 21))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens a local demo")
    }

    private var summary: some View {
        HStack(spacing: 12) {
            Image(systemName: request.phase == .pending ? "clock.fill" : "checkmark.circle.fill")
                .font(.title2)
            VStack(alignment: .leading) {
                Text(request.phase == .pending ? "Request Sent" : "Request Reviewed")
                    .font(.headline)
                if request.phase == .pending {
                    Text("Waiting for admin approval.").font(.footnote)
                }
            }
            Spacer(minLength: 0)
            Button("Review") { review = true }.buttonStyle(.glass)
        }
        .padding(14)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 28))
    }
}
