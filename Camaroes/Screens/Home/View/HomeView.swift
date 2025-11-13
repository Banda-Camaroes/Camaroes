//
//  HomeView.swift
//  Camaroes
//
//  Created by Joje on 13/11/25.
//

import SwiftUI
import Foundation

struct HomeView: View {
    var body: some View {
        NavigationStack{
            VStack{
                NavigationLink(destination: RegisterView()){
                    Text("Registro")
                }
                NavigationLink(destination: LoginView()){
                    Text("Login")
                }
            }
        }
    }
}
