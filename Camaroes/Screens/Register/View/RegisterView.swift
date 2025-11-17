//
//  RegisterView.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import SwiftUI

struct RegisterView: View {
    
    @State var registerVM = RegisterViewModel()
    
    @State private var email: String = ""
    
    @State private var password: String = ""
    
    @State private var userName: String = ""
    
    var body: some View {
        
        VStack {
            Form{
                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                TextField("Nome", text: $userName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                SecureField("Senha", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Button("Criar Conta") {
                    registerVM.registerUser(email: email, password: password, userName: userName)
                }
            }
        }
    }
}

#Preview {
    RegisterView()
}
