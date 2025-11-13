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
    
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    private let authService: any AuthProtocol

    init(
        authService: any AuthProtocol = AuthenticationService(),
    ) {
        self.authService = authService
    }
    
    func executeRequest(_ request: @escaping () async throws -> Void) {
        isLoading = true
        authError = nil
        
        Task {
            do {
                try await request()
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
    
    func signInWithEmailAndPassword(email: String, password: String){
        executeRequest { [weak self] in
            try await self?.authService.signInWithEmailAndPassword(email: email, password: password)
        }
    }
    
    func signOut(){
        executeRequest { [weak self] in
            try await self?.authService.signOut()
        }
    }
}
