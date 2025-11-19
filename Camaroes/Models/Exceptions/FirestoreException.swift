//
//  FirestoreException.swift
//  Camaroes
//
//  Created by Tiago Prestes on 17/11/25.
//

import Foundation

enum FirestoreException: Error {
    case documentNotFound
    case generalError(message: String)
    
    var localizedDescription: String {
        switch self {
        case .documentNotFound:
            return "Não foi encontrado um documento correspondente."
            
        case .generalError(message: let message):
            return message
        }
    }
    
    var description: String {
        switch self {
        case .documentNotFound:
            return "Não foi encontrado um documento correspondente."
            
        case .generalError(message: let message):
            return message
        }
    }
}
