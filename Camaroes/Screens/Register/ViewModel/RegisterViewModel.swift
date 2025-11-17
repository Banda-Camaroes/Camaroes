//
//  RegisterViewModel.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation
import SwiftUI

@MainActor
class RegisterViewModel: ObservableObject {
    // Variáveis FirestoreAuth
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    // Variáveis de formulário
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    var shouldContinue: Bool {
        !email.isEmpty && !password.isEmpty && !username.isEmpty
    }
    
    private let authService: any AuthProtocol
    private let firestoreService: any FirestoreProtocol
    
    init(
        authService: any AuthProtocol = AuthenticationService(),
        firestoreService: any FirestoreProtocol = FirestoreService<User>()
    ) {
        self.authService = authService
        self.firestoreService = firestoreService
    }
    
    // No catch, lançar mensagem de erro e mostrar na tela (Toast?)
    func registerUser() async {
        isLoading = true
        authError = nil
        
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            let userId = try await authService.registerWithEmailAndPassword(
                email: cleanEmail,
                password: cleanPassword
            )
            let user = User(id: userId, userName: cleanUsername, email: cleanEmail)
            let _ = try await firestoreService.registerUser(user, to: "Users")
            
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
