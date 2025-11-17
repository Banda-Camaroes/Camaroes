//
//  StartView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 17/11/25.
//

import SwiftUI

struct StartView: View {
    
    @State private var path: [ScreenNavigation] = []
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                Spacer()
                
                Text("MeioFio")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                VStack(spacing: 16) {
                    RoundedButton(
                        type: .filled,
                        label: "Criar conta",
                        onButtonTap: { path.append(.register) }
                    )
                    
                    RoundedButton(
                        type: .outlined,
                        label: "Fazer login",
                        onButtonTap: { path.append(.login) }
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
            .navigationDestination(for: ScreenNavigation.self) { screen in
                switch screen {
                case .login: LoginView()
                case .register: RegisterView()
                }
            }
            .background(.appBackground)
        }
        .background(.appBackground).ignoresSafeArea()
    }
}

#Preview {
    StartView()
}
