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
    
    // Variáveis de overlay
    @Published var isOverlayVisible: Bool = false
    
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
            showOverlay()
        } catch {
            self.authError = .unknown(error)
            NSLog("Unknown Error: \(error.localizedDescription)")
            showOverlay()
        }
        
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
