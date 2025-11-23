//
//  CamaroesApp.swift
//  Camaroes
//
//  Created by Tiago Prestes on 07/11/25.
//

import SwiftUI
import FirebaseCore
//import SwiftData

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        
        return true
    }
}

@main
struct CamaroesApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    @StateObject private var userManager = UserManager.shared
    @StateObject private var permissionManager = PermissionManager()
    
    var body: some Scene {
        WindowGroup {
            NavigationView {
                ContentView()
                    .preferredColorScheme(.light)
                    .environmentObject(userManager)
                    .environmentObject(permissionManager)
            }
        }
//        .modelContainer(for: [CachedMemory.self])
    }
}

