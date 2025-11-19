//
//  MapViewModel.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import Foundation
import MapKit
import Combine

@MainActor
class MapViewModel: ObservableObject {
    // Por enquanto, o RAIO TOTAL DE BUSCA está em 500m e o RAIO VISÍVEL em 200m
    private let VISIBLE_RADIUS: Double = 200
    
    private var locationService: LocationService
    private let authService = AuthenticationService()
    private let memoryService = FirestoreService<Memory>()
    private let userService = FirestoreService<User>()
    
    // Variáveis de mapa
    @Published var camera: MapCameraPosition = .userLocation(followsHeading: true, fallback: .automatic)
    private var allMemories: [Memory] = []
    @Published var availableMemories: [Memory] = []
    @Published var unavailableMemories: [Memory] = []
    
    // Variáveis de overlay
    @Published var clickedMemory: Memory?
    @Published var isOverlayVisible: Bool = false
    @Published var isAddingMemory: Bool = false
    
    // Variáveis de formulário
    @Published var titleText: String = ""
    @Published var descriptionText: String = ""

    // Combine
    private var cancellables = Set<AnyCancellable>()
    
    init(
        locationService: LocationService = LocationService(),
    ) {
        self.locationService = locationService
        locationService.startUpdatingLocation()
        
        // Observa a primeira atualização de location e chama loadMemoriesByGeospatialRange
        // Por causa de prefix(1), o Publisher se resolve após a primeira atualização de location
        // ps. $location funciona como ums stream: nil → nil → CLLocation(…) → CLLocation(…)
        locationService.$location
            .compactMap { $0 }
            .prefix(1)
            .sink { [weak self] _ in
                guard let self else { return }
                Task { try? await self.loadMemoriesByGeospatialRange() }
            }
            .store(in: &cancellables)
        
        locationService.onSignificantLocationUpdate = { [weak self] newLocation in
            guard let self else { return }
            self.updateMemoryAccessBasedOnMovement()
        }
    }
    
    // TODO: fazer request a cada tantos minutos? (3)
    // TODO: manter as memórias que ele já passou nessa sessão no mapa (2)
    
    // Adicionar uma memória
    //MARK: N seria throw mas sim do/catch -> tratar error posteriormente
    func createMemory() async throws {
        guard let location = locationService.location else {
            throw LocationException.noLocationLoaded
        }
        
        // Pegar informações do usuário autenticado
        let userId = try await authService.getUserUID()
        let user = try await getUserById(userId)
        
        if titleText.isEmpty || descriptionText.isEmpty {
            return
        }
        
        let memory = Memory(
            title: titleText,
            description: descriptionText,
            userId: user.id,
            username: user.userName,
            coordinates: location.coordinate
        )
        
        let _ = try await memoryService.insertDocument(memory, to: "Memories")
        availableMemories.append(memory)
        allMemories.append(memory)
        resetInputFields()
        dismissOverlay()
    }
    
    
    // Buscar memórias com base em raio (metros)
    //MARK: N seria throw mas sim do/catch -> tratar error posteriormente
    func loadMemoriesByGeospatialRange(_ radius: Double = 500) async throws {
        guard let location = locationService.location else {
            throw LocationException.noLocationLoaded
        }
        
        let memories = try await memoryService.getDocumentsByGeospatialRange(
            from: "Memories",
            center: location.coordinate,
            radius: radius
        )
        
        allMemories = memories
        filterMemoriesByDistance(center: location)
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
    
    // Encontrar o usuário que está criando a memória
    private func getUserById(_ id: String) async throws -> User {
        // Talvez seja interessante colocar um limite no service para essa query. Ou criar uma função que retorna somente um.
        let users = try await userService.getDocuments(from: "Users", where: "id", isEqualTo: id)
        guard let user = users.first else {
            throw FirestoreException.documentNotFound
        }
        
        return user
    }
    
    // Filtrar com distâncias reais entre pontos CLLocation 2D e delimitar memórias inacessíveis
    private func filterMemoriesByDistance(center: CLLocation) {
        var available: [Memory] = []
        var unavailable: [Memory] = []
        
        for memory in allMemories {
            let point = CLLocation(latitude: memory.latitude, longitude: memory.longitude)
            let distance = center.distance(from: point)
            distance >= VISIBLE_RADIUS ? unavailable.append(memory) : available.append(memory)
        }
        
        withAnimation {
            availableMemories = available
            unavailableMemories = unavailable
        }
    }
    
    private func resetInputFields() {
        titleText = ""
        descriptionText = ""
    }
    
    // Pega o valor da localização em um ponto específico (não é uma referência)
    // Isso é usado para saber o quanto o usuário andou e atualizar o acesso as memórias
    // Para otimizar, pensei em atualizar o acesso a cada 20 ou 30 metros percorridos
    //MARK: N seria throw mas sim do/catch -> tratar error posteriormente
    private func updateMemoryAccessBasedOnMovement() {
        do {
            guard let location = locationService.location else {
                throw LocationException.noLocationLoaded
            }
            
            filterMemoriesByDistance(center: location)
        } catch {
            print(error.localizedDescription)
        }
    }
}
