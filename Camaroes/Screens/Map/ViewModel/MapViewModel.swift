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
import SwiftData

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
    @Published var availableMemories: [Memory] = []
    @Published var unavailableMemories: [Memory] = []
    private var archivedMemoriesIds: [String] = []
    
    // Variáveis de refresh para chamadas de API
    private var autoRefreshTask: Task<Void, Never>? = nil
    private var refreshTimer: UInt64 = 60 * 1_000_000_000 // 1 min
    
    // Variáveis de overlay
    @Published var clickedMemoryIndex: Int?
    @Published var isOverlayVisible: Bool = false
    @Published var isAddingMemory: Bool = false
    @Published var isToastVisible: Bool = false
    @Published var toastError: Error? = LocationException.noLocationLoaded
    
    // Variáveis de formulário
    @Published var titleText: String = ""
    @Published var descriptionText: String = ""
    
    // Combine
    private var cancellables = Set<AnyCancellable>()
    
    // Cache
    private var cache: MemoryCache?
    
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
                Task { await self.loadMemories() }
                startAutoRefresh() // Iniciar timer para chamar API
            }
            .store(in: &cancellables)
        
        locationService.onSignificantLocationUpdate = { [weak self] newLocation in
            guard let self else { return }
            self.updateMemoryAccessBasedOnMovement()
        }
    }
    
    deinit {
        autoRefreshTask?.cancel()
    }
    
    // MARK: - MEMORIES
    // Faz o carregamento inicial de memórias no mapa. Isso inclui cache local e resposta do banco de dados geral
    func loadMemories(_ radius: Double = 400) async {
        do {
            guard let location = locationService.location else {
                throw LocationException.noLocationLoaded
            }
            
            var memories = try await memoryService.getDocumentsByGeospatialRange(
                from: "Memories",
                center: location.coordinate,
                radius: radius
            )
            
//            let cachedMemories = loadMemoriesFromCache()
//            memories.append(contentsOf: cachedMemories)
//            writeMemoriesToCache(memories)
            archivedMemoriesIds = try await getUserArchivedMemoriesIds()
            
            if !memories.isEmpty { HapticPlayer.shared.play() }
            
            filterMemoriesByDistance(memories: memories, center: location)
        } catch {
            toastError = error
            showToast()
        }
    }
    
    // Adicionar uma memória
    func createMemory() async {
        do {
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
            
            resetInputFields()
            dismissOverlay()
            
            withAnimation {
                availableMemories.append(memory)
            }
        } catch {
            toastError = error
            showToast()
        }
    }
    
    func handleMemoryArchive(_ memory: Memory) async -> Bool {
        do {
            let userId = try await authService.getUserUID()
            if memory.isArchived {
                try await userService.deleteFromArrayField(memory.id, field: "archivedMemories", to: "Users", for: userId)
                NSLog("Removed memory (\(memory.id)) from user archivedMemories")
            } else {
                try await userService.updateArrayField(memory.id, field: "archivedMemories", to: "Users", for: userId)
                NSLog("Saved memory (\(memory.id)) to user archivedMemories")
            }
            
            return true
        } catch {
            toastError = error
            showToast()
            return false
        }
    }
    
    private func getUserArchivedMemoriesIds() async throws -> [String] {
        let userId = try await authService.getUserUID()
        let user = try await getUserById(userId)
        return user.archivedMemories
    }
    
    // Buscar memórias do banco de dados com base em raio (metros)
    private func getMemoriesByGeospatialRange(_ radius: Double = 500) async throws -> [Memory] {
        guard let location = locationService.location else {
            throw LocationException.noLocationLoaded
        }
        
        let memories = try await memoryService.getDocumentsByGeospatialRange(
            from: "Memories",
            center: location.coordinate,
            radius: radius
        )
        
        return memories
    }
    
    // Filtrar com distâncias reais entre pontos CLLocation 2D e delimitar memórias inacessíveis
    private func filterMemoriesByDistance(memories: [Memory], center: CLLocation) {
        var allMemories = memories
        var available: [Memory] = []
        var unavailable: [Memory] = []
        
        // Checa se alguma memória já está arquivado pelo usuário e
        allMemories = allMemories.map { m in
            var memory = m // Cópia pois "m" é naturalmente let e imutável
            let contains = archivedMemoriesIds.contains(memory.id)
            memory.isArchived = contains
            memory.isRead = contains
            return memory
        }
        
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
    
    // MARK: - MAP UPDATES
    // Pega o valor da localização em um ponto específico (não é uma referência)
    // Isso é usado para saber o quanto o usuário andou e atualizar o acesso as memórias
    // Para otimizar, pensei em atualizar o acesso a cada 20 ou 30 metros percorridos
    private func updateMemoryAccessBasedOnMovement() {
        do {
            guard let location = locationService.location else {
                throw LocationException.noLocationLoaded
            }
            
            let memories = availableMemories + unavailableMemories
            filterMemoriesByDistance(memories: memories, center: location)
        } catch {
            toastError = error
            showToast()
        }
    }
    
    // Busca memórias próximas no Firebase a cada X minutos
    private func startAutoRefresh() {
        autoRefreshTask = Task { [weak self] in
            guard let self else { return }
            
            while !Task.isCancelled {
                do {
                    guard let location = locationService.location else {
                        throw LocationException.noLocationLoaded
                    }
                    
                    var localMemories = availableMemories + unavailableMemories // já incluí o cache se ele estiver habilitado
                    let memories = try await self.getMemoriesByGeospatialRange()
                    let newMemories = memories.filter { m in
                        !localMemories.contains(where: { $0.id == m.id })
                    }
                    
                    if newMemories.count > 0 {
                        localMemories.append(contentsOf: newMemories)
//                        writeMemoriesToCache(localMemories) // Adiciona novas memórias na cache
                        
                        HapticPlayer.shared.play()
                        
                        filterMemoriesByDistance(memories: localMemories, center: location)
                        NSLog("Found \(newMemories.count) new memories and added to map")
                    }
                    
                    NSLog("Finished search for new memories")
                    try await Task.sleep(nanoseconds: refreshTimer)
                } catch {
                    toastError = error
                    showToast()
                }
            }
        }
    }
    
    // MARK: - UI/UX
    func onTapAvailableMemory(_ memory: Memory) {
        clickedMemoryIndex = availableMemories.firstIndex(of: memory)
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
            self.clickedMemoryIndex = nil
        }
    }
    
    func showToast() {
        //Erro --> vem de ToastError
        withAnimation(.easeInOut(duration: 1)) {
            isToastVisible = true
        }
        
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            dismissToast()
        }
    }
    
    func dismissToast() {
        withAnimation(.easeInOut(duration: 1)) {
            isToastVisible = false
        } completion: { [weak self]  in
            guard let self else { return }
            self.toastError = nil
        }
    }
    
    private func resetInputFields() {
        titleText = ""
        descriptionText = ""
    }
    
    // MARK: - CACHE
    func setupCache(context: ModelContext) {
        cache = MemoryCache(context: context)
    }
    
    private func loadMemoriesFromCache() -> [Memory] {
        let cachedMemories = cache?.loadAll() ?? []
        return cachedMemories
    }
    
    private func writeMemoriesToCache(_ memories: [Memory]) {
        if memories.isEmpty { return }
        cache?.add(memories: Array(memories))
    }
    
    // MARK: - HELPER FUNCTIONS
    // Encontrar o usuário que está criando a memória
    private func getUserById(_ id: String) async throws -> User {
        // Talvez seja interessante colocar um limite no service para essa query. Ou criar uma função que retorna somente um.
        let users = try await userService.getDocuments(from: "Users", where: "id", isEqualTo: id)
        guard let user = users.first else {
            throw AuthErrors.userNotFound
        }
        
        return user
    }
}
