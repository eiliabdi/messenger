//
//  TelegramCloneApp.swift
//  TelegramClone
//
//  Created by Eilia Baradari on 09/06/1404 AP.
//

import SwiftUI

@main
struct TelegramCloneApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
