//
//  MapViewModel.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import Foundation
import MapKit

class MapViewModel: ObservableObject {
    // MARK: POR ENQUANTO, RAIO TOTAL DE BUSCA ESTÁ EM 500m E O RAIO VISÍVEL EM 200m
    private let VISIBLE_RADIUS: Double = 200
    
    private let firestoreService = FirestoreService<Memory>()
    private let locationService = LocationService()
    
    @Published var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @Published var availableMemories: [Memory] = []
    @Published var unavailableMemories: [Memory] = []
    
    // Buscar memórias com base em raio (metros)
    private func loadMemoriesByGeospatialRange(_ radius: Double = 500) async throws {
        guard let location = locationService.location else {
            print("localização indisponível")
            throw LocationException.noLocationLoaded
        }
        
        let memories = try await firestoreService.getDocumentsByGeospatialRange(
            from: "Memories",
            center: location.coordinate,
            radius: radius
        )
        
        filterMemoriesByDistance(memories, center: location)
    }
    
    // Filtrar com distâncias reais entre pontos CLLocation 2D
    // Delimitar memórias inacessíveis
    private func filterMemoriesByDistance(_ memories: [Memory], center: CLLocation) {
        for memory in memories {
            let point = CLLocation(latitude: memory.latitude, longitude: memory.longitude)
            let distance = center.distance(from: point)
            distance >= VISIBLE_RADIUS ? unavailableMemories.append(memory) : availableMemories.append(memory)
        }
    }
    
    // Adicionar uma memória
    // Campo de visão do user annotation
}
