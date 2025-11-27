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
            ZStack {
                Image(.bricks)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 330, height: 645)
                
                VStack {
                    Spacer()
                    
                    Image(.appLogo)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 250, height: 194)
                    
                    
                    Spacer()
                    
                    VStack(spacing: 16) {
                        RoundedButton(
                            type: .lightFilled,
                            label: "Criar conta",
                            onButtonTap: { path.append(.register) }
                        )
                        
                        RoundedButton(
                            type: .darkOutlined,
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
            }
            .background(.appDarkPurple)
        }
        .background(.appDarkPurple).ignoresSafeArea()
    }
}

#Preview {
    StartView()
}
