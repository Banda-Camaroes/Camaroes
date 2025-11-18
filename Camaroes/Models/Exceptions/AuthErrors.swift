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
            return "E-mail e/ou senha inválido(s). Tente novamente."
            
        case .userAlreadyExists:
            return "Este usuário já está cadastrado."
            
        case .userNotFound:
            return "Usuário não encontrado."
            
        case .weakPassword:
            return "Senha muito fraca."
            
        case .networkErrors:
            return "Erro de conexão. Tente novamente."
            
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
