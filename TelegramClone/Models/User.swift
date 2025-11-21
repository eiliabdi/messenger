import Foundation

struct User: Codable, Identifiable, Equatable {
    var id: String        // user id (unique) — e.g. "soheil123"
    var displayName: String
    var avatarPath: String?
}
