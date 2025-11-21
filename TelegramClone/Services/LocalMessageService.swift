import Foundation
import Combine

final class LocalMessageService: ObservableObject {
    @Published private(set) var messagesByConversation: [String: [Message]] = [:]
    private let storageKey = "TelegramClone_Messages"

    init() {
        load()
    }

    func send(message: Message) {
        let convID = conversationID(between: message.from, and: message.to)
        var conv = messagesByConversation[convID] ?? []
        conv.append(message)
        messagesByConversation[convID] = conv
        save()
    }

    func fetchConversation(with otherID: String, for currentUserID: String) -> [Message] {
        return messagesByConversation[conversationID(between: currentUserID, and: otherID)] ?? []
    }

    func conversations(for currentUserID: String) -> [String] {
        return messagesByConversation.keys.sorted()
    }

    func delete(message: Message) {
        let convID = conversationID(between: message.from, and: message.to)
        guard var conv = messagesByConversation[convID] else { return }
        
        if let index = conv.firstIndex(where: { $0.id == message.id }) {
            conv.remove(at: index)
            messagesByConversation[convID] = conv
            save()
        }
    }

    private func conversationID(between a: String, and b: String) -> String {
        return [a,b].sorted().joined(separator: "-")
    }

    private func save() {
        if let data = try? JSONEncoder().encode(messagesByConversation) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let dict = try? JSONDecoder().decode([String: [Message]].self, from: data) else { return }
        messagesByConversation = dict
    }
}
