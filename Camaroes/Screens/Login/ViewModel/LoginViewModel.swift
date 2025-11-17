//
//  RegisterViewModel.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation
import SwiftUI

@MainActor
class LoginViewModel: ObservableObject {
    // Variáveis AuthStore
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    // Variáveis de formulário
    @Published var email: String = ""
    @Published var password: String = ""
    var shouldContinue: Bool {
        !email.isEmpty && !password.isEmpty
    }
    
    private let authService: any AuthProtocol

    init(
        authService: any AuthProtocol = AuthenticationService(),
    ) {
        self.authService = authService
    }
    
    func loginUser() async {
        isLoading = true
        authError = nil
        
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            try await authService.signInWithEmailAndPassword(email: cleanEmail, password: cleanPassword)
            NSLog("User registered successfully")
        } catch let error as AuthErrors {
            self.authError = error
            NSLog("Auth Error: \(error.localizedDescription)")
        } catch {
            self.authError = .unknown(error)
            NSLog("Unknown Error: \(error.localizedDescription)")
        }
        
        isLoading = false
    }
}
