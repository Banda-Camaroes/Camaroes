//
//  FirestoreProtocol.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation
import FirebaseFirestore
import CoreLocation

protocol FirestoreProtocol {
    
    associatedtype Model: Codable
    
    func getAllDocuments(from collection: String) async throws -> [Model]
    
    func getDocuments(from collection: String, where field: String, isEqualTo value: String) async throws -> [Model]
    
    func getDocumentsList(from collection: String, where field: String, in values: [Any]) async throws -> [Model]
    
    func getDocumentsByGeospatialRange(from collection: String, center: CLLocationCoordinate2D, radius: Double) async throws -> [Model]

    func insertDocument(_ document: Model, to collection: String, ) async throws -> DocumentReference
    
    func updateArrayField(_ value: String, field: String, to collection: String, for userId: String) async throws
    
    func updateStringDocumentByUUID(_ id: String, onField field: String, to newValue: String, in collection: String) async throws
    
    func updateIntDocumentByUUID(_ id: String, onField field: String, to newValue: Int, in collection: String) async throws
    
    func registerUser(_ document: some UserProtocol, to collection: String) async throws -> DocumentReference
    
    func deleteUserAssociatedData(forUID uid: String) async throws
    
    func deleteFromArrayField(_ value: String, field: String, to collection: String, for userId: String) async throws
    
    func deleteMemory(memoryId: String, completion: @escaping (Error?) -> Void)
}



