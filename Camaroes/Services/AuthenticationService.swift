//
//  AuthenticationService.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Firebase
import FirebaseAuth
import Foundation

struct AuthenticationService: AuthProtocol{
    
    func getUserUID() async throws -> String {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw AuthErrors.userNotFound
        }
        return uid
    }
    
    func registerWithEmailAndPassword(email: String, password: String) async throws -> String {
        do {
            let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
            NSLog("User registered in successfully, UID: \(authResult.user.uid)")
            return authResult.user.uid
            
        } catch let error as NSError {
            
            switch AuthErrorCode(rawValue: error.code) {
            case .emailAlreadyInUse:
                throw AuthErrors.userAlreadyExists
            case .invalidCredential:
                throw AuthErrors.invalidCredential
            case .invalidEmail:
                throw AuthErrors.invalidEmail
            case .weakPassword:
                throw AuthErrors.weakPassword
            case .networkError:
                throw AuthErrors.networkErrors
            default:
                throw AuthErrors.unknown(error)
            }
        }
    }
    
    func signInWithEmailAndPassword(email: String, password: String) async throws {
        do {
            let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
            NSLog("User signed in successfully, UID: \(authResult.user.uid)")
        } catch let error as NSError {
            
            switch AuthErrorCode(rawValue: error.code) {
            case .wrongPassword, .userNotFound, .invalidEmail, .invalidCredential:
                throw AuthErrors.invalidCredential
            case .networkError:
                throw AuthErrors.networkErrors
            default:
                throw AuthErrors.unknown(error)
            }
        }
    }
    
    func signOut() async throws{
        do {
            try Auth.auth().signOut()
            NSLog("User signed out successfully")
        } catch let error {
            NSLog("Error signing out: \(error.localizedDescription)")
            throw AuthErrors.unknown(error)
        }
    }
    
    func deleteUser() async throws {
        do {
            try await Auth.auth().currentUser?.delete()
            NSLog("User deleted successfully")
        } catch let error {
            NSLog("Error deleting user: \(error.localizedDescription)")
            throw AuthErrors.unknown(error)
        }
    }
}
