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
                Input(type: .inline, label: "Apelido", text: $viewModel.username)
                Input(type: .inline, label: "E-mail", text: $viewModel.email)
                Input(type: .secure ,label: "Senha", text: $viewModel.password)
            }
            
            RoundedButton(
                type: .filled,
                label: "Prosseguir",
                onButtonTap: { Task {await viewModel.registerUser()} }
            )
                .disabled(!viewModel.shouldContinue)
            
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    RegisterView()
}
