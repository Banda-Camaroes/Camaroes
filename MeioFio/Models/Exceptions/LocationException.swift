//
//  LocationException.swift
//  Camaroes
//
//  Created by Tiago Prestes on 07/11/25.
//

import Foundation

enum LocationException: Error {
    case noLocationLoaded
    case noPlacemarkFound
    case noCompleteAddressFound
    case generalError(message: String)
    
    var localizedDescription: String {
        switch self {
        case .noLocationLoaded:
            return "Não foi possível carregar sua localização atual. Verifique seu GPS."

        case .noPlacemarkFound:
            return "Não conseguimos identificar informações do local para essas coordenadas. Tente mover o mapa ou ajustar o endereço."
            
        case .noCompleteAddressFound:
            return "O endereço encontrado está incompleto. Ajuste o local selecionado ou tente novamente mais tarde."
            
        case .generalError(message: let message):
            return message
        }
    }
    
    var description: String {
        switch self {
        case .noLocationLoaded:
            return "Não foi possível carregar sua localização atual. Verifique seu GPS."

        case .noPlacemarkFound:
            return "Não conseguimos identificar informações do local para essas coordenadas. Tente mover o mapa ou ajustar o endereço."
            
        case .noCompleteAddressFound:
            return "O endereço encontrado está incompleto. Ajuste o local selecionado ou tente novamente mais tarde."
            
        case .generalError(message: let message):
            return message
        }
    }
}
