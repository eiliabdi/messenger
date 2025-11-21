import SwiftUI

struct RootView: View {
    @EnvironmentObject var accountManager: AccountManager

    var body: some View {
        if accountManager.isLoggedIn() {
            ChatListView()
        } else {
            LoginView().environmentObject(accountManager)
        }
    }
}
