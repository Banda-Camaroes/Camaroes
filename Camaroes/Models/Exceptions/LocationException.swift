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
}
