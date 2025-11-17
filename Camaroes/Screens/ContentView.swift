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
        Group {
            // MARK: A transição tá muito repentina. Ia ser interessante colocar uma animação
            // MARK: Também seria legal por um aviso se o login/cadastro deu certo ou errado
            // MARK: Após o cadastro, precisa redirecionar o usuário para login
            if userManager.userSession != nil {
                MapView()
            } else {
                StartView()
            }
        }
    }
}

#Preview {
    ContentView()
}
