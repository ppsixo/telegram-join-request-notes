import Foundation

struct Request {
    static let characterLimit = 120
    enum Phase { case ready, pending, approved, dismissed }
    private(set) var phase: Phase = .ready
    private(set) var message: String?

    static func clipped(_ draft: String) -> String {
        String(draft.prefix(characterLimit))
    }

    mutating func submit(_ draft: String) {
        guard phase == .ready else { return }
        let text = Self.clipped(draft).trimmingCharacters(in: .whitespacesAndNewlines)
        message = text.isEmpty ? nil : text
        phase = .pending
    }

    mutating func decide(approve: Bool) {
        guard phase == .pending else { return }
        phase = approve ? .approved : .dismissed
        message = nil
    }
}
