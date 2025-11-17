//
//  RegisterView.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import SwiftUI

struct LoginView: View {
    
    @State var loginVM = LoginViewModel()
    
    @State private var email: String = ""
    
    @State private var password: String = ""
    
    @State private var userName: String = ""
    
    var body: some View {
        
        VStack {
            Form{
                
                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                SecureField("Senha", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Button("Entrar na Conta") {
                    loginVM.signInWithEmailAndPassword(email: email, password: password)
                    
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
