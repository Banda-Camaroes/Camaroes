//
//  UserManager.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//


import Foundation
import Firebase
import FirebaseAuth

class UserManager: ObservableObject {
    
    static let shared = UserManager()
    
    @Published var userSession: FirebaseAuth.User?
    
    private var authStateHandler: AuthStateDidChangeListenerHandle?
    
    private init() {
        self.authStateHandler = Auth.auth().addStateDidChangeListener { [weak self] auth, user in
            self?.userSession = user
        }
    }
    
    
}
