//
//  AuthErrors.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//


import Foundation

enum AuthErrors: Error {
    case invalidCredentials
    case userAlreadyExists
    case userNotFound
    case weakPassword
    case networkErrors
    case unknown(Error)
    
    var localizedDescription: String {
        
        switch self {
            
        case .invalidCredentials:
            return "Invalid credentials"
            
        case .userAlreadyExists:
            return "User already exists"
            
        case .userNotFound:
            return "User not found"
            
        case .weakPassword:
            return "Weak password"
            
        case .networkErrors:
            return "Network error"
            
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
