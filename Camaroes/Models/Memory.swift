//
//  Memory.swift
//  Camaroes
//
//  Created by Tiago Prestes on 12/11/25.
//

import Foundation
import CoreLocation

struct Memory: MemoryProtocol {
    var id: String
    var userId: String // referência para query WHERE
    var username: String // reduz a necessidade de fazer uma query para /users
    var title: String
    var description: String
    var createdAt: String
    var latitude: Double
    var longitude: Double
    
    init(title: String,  description: String, userId: String, username: String, coordinates: CLLocationCoordinate2D) {
        self.id = UUID().uuidString
        self.userId = userId
        self.username = username
        self.title = title
        self.description = description
        self.createdAt = Date().toString()
        self.latitude = coordinates.latitude
        self.longitude = coordinates.longitude
    }
}
