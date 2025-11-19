//
//  AuthErrors.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//


import Foundation

enum AuthErrors: Error {
    case invalidCredential
    case userAlreadyExists
    case userNotFound
    case weakPassword
    case networkErrors
    case invalidUsername
    case invalidEmail
    case unknown(Error)
    
    var localizedDescription: String {
        switch self {
            // This e-mail address is badly formatted
        case .invalidEmail:
            return "O e-mail informado não é válido."
            
        case .invalidUsername:
            return "O apelido precisa ter no mínimo 3 caracteres."
            
        case .invalidCredential:
            return "E-mail e/ou senha inválido(s). Tente novamente."
            
        case .userAlreadyExists:
            return "Um usuário com esse e-mail já está cadastrado."
            
        case .userNotFound:
            return "Usuário não encontrado. Verifique o e-mail e tente novamente."
            
        case .weakPassword:
            return "A senha é muito fraca. É necessário incluir no mínimo 6 caracteres."
            
        case .networkErrors:
            return "Erro de conexão com o servidor. Tente novamente."
            
        case .unknown(let error):
            return error.localizedDescription
        }
    }
    
    var description: String {
        switch self {
            // This e-mail address is badly formatted
        case .invalidEmail:
            return "O e-mail informado não é válido."
            
        case .invalidUsername:
            return "O apelido precisa ter no mínimo 3 caracteres."
            
        case .invalidCredential:
            return "E-mail e/ou senha inválido(s). Tente novamente."
            
        case .userAlreadyExists:
            return "Um usuário com esse e-mail já está cadastrado."
            
        case .userNotFound:
            return "Usuário não encontrado. Verifique o e-mail e tente novamente."
            
        case .weakPassword:
            return "A senha é muito fraca. É necessário incluir no mínimo 6 caracteres."
            
        case .networkErrors:
            return "Erro de conexão com o servidor. Tente novamente."
            
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
