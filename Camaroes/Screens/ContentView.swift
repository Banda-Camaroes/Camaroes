//
//  ContentView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 07/11/25.
//

import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject private var userManager: UserManager
    @EnvironmentObject private var permissionManager: PermissionManager
    
    var body: some View {
        VStack {
            if userManager.userSession == nil {
                StartView()
                    .transition(.opacity)
            } else if !permissionManager.isAuthorized {
                PermissionView()
                    .transition(.opacity)
            } else {
                MainContainerView()
                    .transition(.opacity)
            }
        }
    }
}

#Preview {
    ContentView()
}
