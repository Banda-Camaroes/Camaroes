//
//  RegisterView.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import SwiftUI

struct RegisterView: View {
    
    @StateObject var viewModel = RegisterViewModel()
    @StateObject private var keyboard = KeyboardObserver()
    
    var body: some View {
        
        VStack(spacing: 48) {
            Text("Cadastro")
                .font(.title.bold())
            
            VStack(spacing: 16) {
                Input(
                    type: .inline,
                    label: "Apelido",
                    placeholder: "Nome",
                    text: $viewModel.username
                )
                
                Input(
                    type: .inline,
                    label: "E-mail",
                    placeholder: "seunome@email.com",
                    text: $viewModel.email
                )
                
                Input(
                    type: .secure ,
                    label: "Senha",
                    placeholder: "Insira sua senha aqui",
                    text: $viewModel.password
                )
            }
            
            RoundedButton(
                type: .filled,
                label: "Prosseguir",
                onButtonTap: { Task {await viewModel.registerUser()} }
            )
            .disabled(!viewModel.shouldContinue)
            
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.horizontal, 24)
        .padding(.bottom, keyboard.keyboardHeight * 0.4) // teclado
        .background(.appBackground)
        .animation(.easeInOut(duration: 0.28), value: keyboard.keyboardHeight) // anima suavemente
        .overlay(alignment: .top) {
            if viewModel.isOverlayVisible {
                
                if let authError = viewModel.authError {
                    Toast(type: .failure, label: authError.localizedDescription)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 114)
                        .transition(.move(edge: .top))
                } else {
                    Toast(type: .success, label: "Tudo certo! Seu cadastro foi realizado com sucesso.")
                        .padding(.horizontal, 24)
                        .padding(.vertical, 114)
                        .transition(.move(edge: .top))
                }
                
            }
        }
        .ignoresSafeArea(.keyboard)
    }
}

#Preview {
    RegisterView()
}
