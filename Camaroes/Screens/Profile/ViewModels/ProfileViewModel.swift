//
//  ProfileViewModel.swift
//  Camaroes
//
//  Created by Joje on 14/11/25.
//

import Foundation
import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    @Published var savedMemories: [Memory] = []
    @Published var userMemories: [Memory] = []
    @Published var userProfile: User?
    
    let authService: any AuthProtocol
    
    init(authService: any AuthProtocol = AuthenticationService()) {
        self.authService = authService
    }
    
    func executeRequest(_ request: @escaping () async throws -> Void) {
        isLoading = true
        authError = nil
        
        Task {
            do {
                try await request()
            } catch let error as AuthErrors {
                self.authError = error
                NSLog("Auth Error: \(error.localizedDescription)")
            } catch {
                self.authError = .unknown(error)
                NSLog("Unknown Error: \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    func getUserName() -> String {
        guard let userProfile = userProfile else {
            NSLog("Warning: userProfile is nil in getUserName()")
            return "Usuário"
        }
        return userProfile.userName
    }
    
    func getUserEmail() -> String {
        guard let userSession = UserManager.shared.userSession else {
            return "no email found"
        }
        return userSession.email ?? "email not found"
    }
    
    func getArchivedMemories() -> [String] {
        guard let userProfile = userProfile else {
            NSLog("Warning: userProfile is nil in getArchivedMemories()")
            return []
        }
        return userProfile.archivedMemories
    }
    
    // MARK: - Nova Função para Salvar/Desalvar
    func toggleArchive(_ memory: Memory) async -> Bool {
            guard let uid = UserManager.shared.userSession?.uid,
                  let currentProfile = userProfile else {
                return false
            }
            
            let userService = FirestoreService<User>()
            let isArchived = currentProfile.archivedMemories.contains(memory.id)
            
            do {
                if isArchived {
                    try await userService.deleteFromArrayField(memory.id, field: "archivedMemories", to: "Users", for: uid)
                    
                    if let index = self.userProfile?.archivedMemories.firstIndex(of: memory.id) {
                        self.userProfile?.archivedMemories.remove(at: index)
                    }
                    
                    self.savedMemories.removeAll { $0.id == memory.id }
                    
                    NSLog("Removed memory (\(memory.id))")
                } else {
                    try await userService.updateArrayField(memory.id, field: "archivedMemories", to: "Users", for: uid)
                    
                    self.userProfile?.archivedMemories.append(memory.id)
                    
                    var memoryToAdd = memory
                    memoryToAdd.isArchived = true
                    self.savedMemories.append(memoryToAdd)
                    
                    NSLog("Saved memory (\(memory.id))")
                }
                return true
            } catch {
                NSLog("Error toggling archive: \(error.localizedDescription)")
                return false
            }
        }
    
    func fetchUserData(for userID: String? = nil) {
        executeRequest {
            let targetUserID = userID ?? UserManager.shared.userSession?.uid
                
            guard let uid = targetUserID else {
                NSLog("Error: No user logged in - UserSession is nil")
                return
            }
            
            NSLog("Fetching data for user: \(uid)")
            
            // Criar instância específica para User
            let userService = FirestoreService<User>()
            
            let userData = try await userService.getDocuments(
                from: "Users",
                where: "id",
                isEqualTo: uid
            )
            
            if let user = userData.first {
                self.userProfile = user
                await self.fetchArchivedMemories()
                NSLog("User data loaded: \(user.userName), archived: \(user.archivedMemories.count)")
            } else {
                NSLog("No user document found for uid: \(uid)")
                self.userProfile = nil
            }
            
            // Criar instância específica para Memory
            let memoryService = FirestoreService<Memory>()
            
            let memoriesData = try await memoryService.getDocuments(
                from: "Memories",
                where: "userId",
                isEqualTo: uid
            )
            
            if !memoriesData.isEmpty {
                self.userMemories = memoriesData
                NSLog("Memories loaded: \(memoriesData.count) memories found")
            } else {
                self.userMemories = []
                NSLog("No memories found for uid: \(uid)")
            }
        }
    }
    
    func fetchArchivedMemories() async {
            guard let memoryIDs = userProfile?.archivedMemories, !memoryIDs.isEmpty else {
                self.savedMemories = []
                return
            }
            
            NSLog("Fetching \(memoryIDs.count) saved memories objects...")
            let memoryService = FirestoreService<Memory>()
            
            do {
                let memories = try await memoryService.getDocumentsList(from: "Memories", where: "id", in: memoryIDs)
                
                self.savedMemories = memories.map { mem in
                    var m = mem
                    m.isArchived = true
                    return m
                }
                NSLog("Loaded \(self.savedMemories.count) saved memory objects.")
            } catch {
                NSLog("Error loading saved memories: \(error)")
            }
        }
    
    func signOut() {
        executeRequest { [weak self] in
            try await self?.authService.signOut()
        }
    }
    
    func deleteAccount() {
        executeRequest { [weak self] in
            guard let uid = UserManager.shared.userSession?.uid else {
                NSLog("Error: No user logged in")
                return
            }
            
            // Criar instância para deletar dados do usuário
            let userService = FirestoreService<User>()
            try await userService.deleteUserAssociatedData(forUID: uid)
            try await self?.authService.deleteUser()
        }
    }
    
    func deleteMemory(at offsets: IndexSet) {

        let idsToDelete = offsets.map { userMemories[$0].id }
        
        DispatchQueue.main.async {
            self.userMemories.remove(atOffsets: offsets)
        }
        
        let service = FirestoreService<Memory>()
        
        idsToDelete.forEach { id in
            service.deleteMemory(memoryId: id) { error in
                if let error = error {
                    print("Erro ao deletar memória \(id): \(error.localizedDescription)")
                }
            }
        }
    }
    
}
