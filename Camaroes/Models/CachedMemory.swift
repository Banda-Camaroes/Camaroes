//
//  CachedMemory.swift
//  MeioFio
//
//  Created by Tiago Prestes on 20/11/25.
//

import Foundation
import CoreLocation
import SwiftData

@Model
class CachedMemory {
    @Attribute(.unique) var id: String
    var userId: String // referência para query WHERE
    var username: String // reduz a necessidade de fazer uma query para /users
    var title: String
    var memoryDescription: String
    var createdAt: String
    var latitude: Double
    var longitude: Double
    var hasRead: Bool
    
    init(title: String,  description: String, userId: String, username: String, coordinates: CLLocationCoordinate2D) {
        self.id = UUID().uuidString
        self.userId = userId
        self.username = username
        self.title = title
        self.memoryDescription = description
        self.createdAt = Date().toString()
        self.latitude = coordinates.latitude
        self.longitude = coordinates.longitude
        self.hasRead = false
    }
    
    init(from memory: Memory) {
        self.id = memory.id
        self.userId = memory.userId
        self.username = memory.username
        self.title = memory.title
        self.memoryDescription = memory.description
        self.createdAt = memory.createdAt
        self.latitude = memory.latitude
        self.longitude = memory.longitude
        self.hasRead = false
    }
}
