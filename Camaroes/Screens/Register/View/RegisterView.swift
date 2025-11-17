//
//  RegisterView.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import SwiftUI

struct RegisterView: View {
    
    @StateObject var viewModel = RegisterViewModel()
    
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
        .frame(maxHeight: .infinity)
        .padding(.horizontal, 24)
        .background(.appBackground).ignoresSafeArea()
    }
}

#Preview {
    RegisterView()
}
