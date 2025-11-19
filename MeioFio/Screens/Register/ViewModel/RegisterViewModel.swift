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
    
    // Variáveis de overlay
    @Published var isOverlayVisible: Bool = false
    
    private let authService: any AuthProtocol
    private let firestoreService: any FirestoreProtocol
    
    init(
        authService: any AuthProtocol = AuthenticationService(),
        firestoreService: any FirestoreProtocol = FirestoreService<User>()
    ) {
        self.authService = authService
        self.firestoreService = firestoreService
    }
    
    func registerUser() async {
        isLoading = true
        authError = nil
        
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Auth já faz a verifiçação de requisitos mínimos de senha, de e-mail
        do {
            if cleanUsername.count < 3 {
                throw AuthErrors.invalidUsername
            }
            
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
        
        showOverlay()
        isLoading = false
    }
    
    func showOverlay() {
        //Erro --> vem de AuthError
        withAnimation(.easeInOut(duration: 1)) {
            isOverlayVisible = true
        }
        
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            dismissOverlay()
        }
    }
    
    func dismissOverlay() {
        withAnimation(.easeInOut(duration: 1)) {
            isOverlayVisible = false
        } completion: { [weak self]  in
            guard let self else { return }
            self.authError = nil
        }

    }
}
