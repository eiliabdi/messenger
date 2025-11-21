import Foundation
import Combine

final class AccountManager: ObservableObject {
    @Published private(set) var currentUser: User?
    private let key = "TelegramClone_CurrentUser"

    init() {
        load()
    }

    func isLoggedIn() -> Bool { currentUser != nil }

    func save(user: User) {
        currentUser = user
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func logout() {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let user = try? JSONDecoder().decode(User.self, from: data) else { return }
        currentUser = user
    }
}
