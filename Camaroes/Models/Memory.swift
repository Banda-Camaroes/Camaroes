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
    
    // Variáveis locais
    var isArchived: Bool = false
    var isRead: Bool = false
    
    // Enum para indicar quais variáveis podem sofre encoding para o Firebase
    enum CodingKeys: String, CodingKey {
        case id, userId, username, title, description, createdAt, latitude, longitude
    }
    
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
    
    init(from cachedMemory: CachedMemory) {
        self.id = cachedMemory.id
        self.userId = cachedMemory.userId
        self.username = cachedMemory.username
        self.title = cachedMemory.title
        self.description = cachedMemory.memoryDescription
        self.createdAt = cachedMemory.createdAt
        self.latitude = cachedMemory.latitude
        self.longitude = cachedMemory.longitude
    }
}
