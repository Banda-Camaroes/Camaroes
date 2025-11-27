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
                .foregroundStyle(.white)
            
            VStack(spacing: 16) {
                Input(
                    type: .inline,
                    coloring: .dark,
                    label: "Apelido",
                    placeholder: "Nome",
                    text: $viewModel.username
                )
                Input(
                    type: .inline,
                    coloring: .dark,
                    label: "E-mail",
                    placeholder: "seunome@email.com",
                    text: $viewModel.email
                )
                Input(
                    type: .secure,
                    coloring: .dark,
                    label: "Senha",
                    placeholder: "Insira sua senha aqui",
                    text: $viewModel.password
                )
            }
            
            RoundedButton(
                type: .lightFilled,
                label: "Prosseguir",
                onButtonTap: { Task { await viewModel.registerUser() } }
            )
            .disabled(!viewModel.shouldContinue)
        }
        .frame(maxHeight: .infinity, alignment: .center)
        
        // Composição e animação
        .padding(.horizontal, 24)
        .padding(.bottom, keyboard.keyboardHeight * 0.4) // mover o teclado quando digita
        .animation(.easeInOut(duration: 0.28), value: keyboard.keyboardHeight) // anima suavemente
        
        // Overlay
        .background(.appDarkPurple)
        .overlay(alignment: .top) {
            if viewModel.isOverlayVisible, let authError = viewModel.authError {
                Toast(type: .failure, label: authError.readableDescription)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 114)
                    .transition(.move(edge: .top))
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    RegisterView()
}
