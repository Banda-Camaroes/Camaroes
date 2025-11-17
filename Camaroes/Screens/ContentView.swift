//
//  ContentView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 07/11/25.
//

import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject private var userManager: UserManager
    
    var body: some View {
        StartView()
//        MapView()
//            .preferredColorScheme(.light)
        //        Group {
        //            if userManager.userSession != nil {
        //                MapView()
        //            } else {
        //                HomeView()
        //
        //            }
        //        }
    }
}

#Preview {
    ContentView()
}
