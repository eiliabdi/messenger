import Foundation

struct Message: Codable, Identifiable {
    let id: String
    let from: String
    let to: String
    let text: String?
    let timestamp: Date
    let type: MessageType
    let localAttachmentPath: String?
    
    enum MessageType: String, Codable {
        case text
        case image
        case file
    }

    init(
        id: String = UUID().uuidString,
        from: String,
        to: String,
        text: String? = nil,
        timestamp: Date = Date(),
        type: MessageType = .text,
        localAttachmentPath: String? = nil
    ) {
        self.id = id
        self.from = from
        self.to = to
        self.text = text
        self.timestamp = timestamp
        self.type = type
        self.localAttachmentPath = localAttachmentPath
    }
}
