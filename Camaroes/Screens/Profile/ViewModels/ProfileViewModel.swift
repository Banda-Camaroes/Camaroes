////
////  ProfileViewModel.swift
////  Camaroes
////
////  Created by Joje on 14/11/25.
////
//
//import Foundation
//import SwiftUI
//
//@MainActor
//class ProfileViewModel: ObservableObject {
//
//    @Published var isLoading = false
//    @Published var authError: AuthErrors?
//
//    @Published var user: Company?
//
//    let authService: any AuthProtocol
//    let dbService: any FirestoreProtocol
//

import Foundation
import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var authError: AuthErrors?
    
    @Published var userMemories: [Memory] = []
    @Published var userProfile: User?
    
    let authService: any AuthProtocol
    let dbService: any FirestoreProtocol

    init(
        authService: any AuthProtocol = AuthenticationService(),
        dbService: any FirestoreProtocol = FirestoreService<User>()
    ) {
        self.authService = authService
        self.dbService = dbService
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
            return "nil"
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
            return []
        }
        return userProfile.archivedMemories
    }
    
    func getSavedMemories() -> [String] {
        return []
    }
    
    func fetchUserData(for userID: String? = nil) {
        executeRequest {
            
            let targetUserID = userID ?? UserManager.shared.userSession?.uid
                
            guard let uid = targetUserID else {
                NSLog("Error: No user logged in")
                return
            }
            
            let userService = FirestoreService<User>()
            
            let userData = try await userService.getDocuments(
                from: "Users",
                where: "userID",
                isEqualTo: uid
            )
            
            if let user = userData.first {
                self.userProfile = user
                NSLog("User data found: \(user.userName)")
            } else {
                NSLog("No user document found for uid: \(uid)")
            }
            
            let memoryService = FirestoreService<Memory>()
            
            let memoriesData = try await memoryService.getDocuments(
                from: "Memories",
                where: "userID",
                isEqualTo: uid
            )
            
            if !memoriesData.isEmpty {
                self.userMemories = memoriesData
                NSLog("Memories data found: \(memoriesData.count) memories for user")
            } else {
                self.userMemories = []
                NSLog("No memories found for uid: \(uid)")
            }
        }
    }
    
    
    func signOut(){
        executeRequest { [weak self] in
            try await self?.authService.signOut()
        }
    }
    
    func deleteAccount(){
        executeRequest { [weak self] in
            guard let uid = UserManager.shared.userSession?.uid else {
                NSLog("Error: No user logged in")
                return
            }
            try await self?.dbService.deleteUserAssociatedData(forUID: uid)
            try await self?.authService.deleteUser()
        }
    }
}

