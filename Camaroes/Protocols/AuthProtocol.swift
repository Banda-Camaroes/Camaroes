//
//  AuthProtocol.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation

//checar pq n ta achando o protocolo
protocol AuthProtocol{
    
    func getUserUID() async throws -> String
    
    func registerWithEmailAndPassword(email: String, password: String) async throws -> String
    
    func signInWithEmailAndPassword(email: String, password: String) async throws
    
    func signOut() async throws
    
    func deleteUser() async throws
}
