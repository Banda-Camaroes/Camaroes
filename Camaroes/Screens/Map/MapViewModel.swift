//
//  MapViewModel.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import Foundation
import MapKit

@MainActor
class MapViewModel: ObservableObject {
    // MARK: POR ENQUANTO, RAIO TOTAL DE BUSCA ESTÁ EM 500m E O RAIO VISÍVEL EM 200m
    private let VISIBLE_RADIUS: Double = 200
    
    private var locationService: LocationService
    private let firestoreService = FirestoreService<Memory>()
    
    @Published var camera: MapCameraPosition = .userLocation(followsHeading: true, fallback: .automatic)
    @Published var availableMemories: [Memory] = []
    @Published var unavailableMemories: [Memory] = []
    
    @Published var clickedMemory: Memory?
    @Published var isOverlayVisible: Bool = false
    @Published var isAddingMemory: Bool = false
    
    @Published var titleText: String = ""
    @Published var descriptionText: String = ""
    
    init(
        locationService: LocationService = LocationService(),
    ) {
        self.locationService = locationService
        locationService.startUpdatingLocation()
    }
    
    // Adicionar uma memória
    //MARK: N seria throw mas sim do/catch -> tratar error posteriormente
    func addMemory() async throws {
        guard let location = locationService.location else {
            throw LocationException.noLocationLoaded
        }
        
        if titleText.isEmpty || descriptionText.isEmpty {
            return
        }
        
        // Aqui pegaria informações do usuário loggado por meio de UserManager
        let memory = Memory(
            title: titleText,
            description: descriptionText,
            userId: "123",
            username: "tigas",
            coordinates: location.coordinate
        )
        
        let _ = try await firestoreService.insertDocument(memory, to: "Memories")
        availableMemories.append(memory)
        resetInputFields()
        dismissOverlay()
    }

    
    // Buscar memórias com base em raio (metros)
    //MARK: N seria throw mas sim do/catch -> tratar error posteriormente
    func loadMemoriesByGeospatialRange(_ radius: Double = 500) async throws {
        guard let location = locationService.location else {
            throw LocationException.noLocationLoaded
        }
        
        let memories = try await firestoreService.getDocumentsByGeospatialRange(
            from: "Memories",
            center: location.coordinate,
            radius: radius
        )
        
        filterMemoriesByDistance(memories, center: location)
    }
    
    func onTapAvailableMemory(_ memory: Memory) {
        clickedMemory = memory
        withAnimation {
            isOverlayVisible = true
        }
    }
    
    func onTapUnavailableMemory() {
        withAnimation {
            isOverlayVisible = true
        }
    }
    
    func onTapActionButton() {
        withAnimation {
            isOverlayVisible = true
            isAddingMemory = true
        }
    }
    
    func dismissOverlay() {
        withAnimation {
            isOverlayVisible = false
            isAddingMemory = false
        } completion: {
            self.clickedMemory = nil
        }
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
    
    private func resetInputFields() {
        titleText = ""
        descriptionText = ""
    }
}
