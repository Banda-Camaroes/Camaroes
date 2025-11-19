//
//  Error.swift
//  Camaroes
//
//  Created by Tiago Prestes on 19/11/25.
//

import Foundation

// Fix para ler mensagem da Exception customizada sem precisar reescrever todos os Enums
// para fazer eles se conformarem ao tipo genérico LocalizedError

extension Error {
    var readableDescription: String {
        // LocationException
        if let locationError = self as? LocationException {
            return locationError.description
        }

        // FirestoreException
        if let firestoreError = self as? FirestoreException {
            return firestoreError.description
        }
        
        // FirestoreException
        if let authError = self as? AuthErrors {
            return authError.description
        }

        // fallback
        return self.localizedDescription
    }
}

