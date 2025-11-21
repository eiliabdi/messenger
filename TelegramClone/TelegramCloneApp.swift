import SwiftUI

@main
struct TelegramCloneApp: App {
    @StateObject private var accountManager = AccountManager()
    @StateObject private var msgService = LocalMessageService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(accountManager)
                .environmentObject(msgService)
        }
    }
}
