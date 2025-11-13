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
    
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    private let authService: any AuthProtocol
    private let firestoreService: any FirestoreProtocol

    init(
        authService: any AuthProtocol = AuthenticationService(),
        firestoreService: any FirestoreProtocol = FirestoreService<User>()
    ) {
        self.authService = authService
        self.firestoreService = firestoreService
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
    
    func registerUser(email: String, password: String, userName: String) {
        executeRequest { [weak self] in
            
            let userID = try await self?.authService.registerWithEmailAndPassword(email: email, password: password)
            
            guard let validUserID = userID else {
                        NSLog("Error, null ID to register company")
                        return
            }
            
            let user = User(id: validUserID, userName: userName, email: email)
            
            let _ = try await self?.firestoreService.registerUser(user, to: "Users")
    
            
            NSLog("User registed successfully")
        }
    }
    
}
