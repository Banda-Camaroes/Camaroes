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
//    init(
//        authService: any AuthProtocol = AuthenticationService(),
//        dbService: any FirestoreProtocol = FirestoreService<User>()
//    ) {
//        self.authService = authService
//        self.dbService = dbService
//    }
//    
//    func executeRequest(_ request: @escaping () async throws -> Void) {
//        isLoading = true
//        authError = nil
//        
//        Task {
//            do {
//                try await request()
//            } catch let error as AuthErrors {
//                self.authError = error
//                NSLog("Auth Error: \(error.localizedDescription)")
//            } catch {
//                self.authError = .unknown(error)
//                NSLog("Unknown Error: \(error.localizedDescription)")
//            }
//            isLoading = false
//        }
//    }
//    
//    func getUserName() -> String {
//        guard let companyProfile = companyProfile else {
//            return "nil"
//        }
//        return companyProfile.userName
//    }
//    
//    func getCompanyName() -> String {
//        guard let companyProfile = companyProfile else {
//            return "nil"
//        }
//        return companyProfile.companyName
//    }
//
//    
//    func getUserEmail() -> String {
//        guard let userSession = UserManager.shared.userSession else {
//            return "no email found"
//        }
//        return userSession.email ?? "email not found"
//    }
//    
//    func fetchCompanyData () {
//        super.executeRequest {
//                
//            guard let uid = UserManager.shared.userSession?.uid else {
//                NSLog("Error: No user logged in")
//                return
//            }
//            
//            let companyService = FirebaseGenericService<Company>()
//            
//            let companyData = try await companyService.getDocuments(from: "Companies", where: "userID", isEqualTo: uid)
//            
//            if let company = companyData.first {
//                self.companyProfile = company
//                NSLog("Company data found: \(company.companyName) - Owner:  \(company.userName)")
//            } else {
//                NSLog("No documents for company found for uid: \(uid)")
//            }
//        }
//    }
//    
//    
//    func signOut(){
//        super.executeRequest { [weak self] in
//            try await self?.service.signOut()
//        }
//    }
//    
//    func deleteAccount(){
//        super.executeRequest { [weak self] in
//            guard let uid = UserManager.shared.userSession?.uid else {
//                NSLog("Error: No user logged in")
//                return
//            }
//            try await self?.fireStoreService?.deleteUserAssociatedData(forUID: uid)
//            try await self?.service.deleteUser()
//        }
//    }
//}
