//
//  FirestoreService.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation
import FirebaseCore
import FirebaseFirestore
import CoreLocation

struct FirestoreService<T: Codable>: FirestoreProtocol {
    
    typealias Model = T
    
    private let db = Firestore.firestore()
    
    //MARK: GENERICS
    func getAllDocuments(from collection: String) async throws -> [T] {
        do {
            let snapshot = try await db.collection(collection).getDocuments()
            print(snapshot.documents.compactMap{$0.data()})
            print(String(describing: Model.self))
            let documents = snapshot.documents.compactMap{ doc -> T? in
                try? doc.data(as: T.self)
            }
            return documents
            
        } catch {
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func getDocuments(from collection: String, where field: String, isEqualTo value: String) async throws -> [T] {
        do {
            let snapshot = try await db.collection(collection).whereField(field, isEqualTo: value).getDocuments()
            let documents = snapshot.documents.compactMap{ doc -> T? in
                try? doc.data(as: T.self)
            }
            return documents
            
        } catch {
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    // radius deve ser passado com medida em metros
    func getDocumentsByGeospatialRange(from collection: String, center: CLLocationCoordinate2D, radius: Double) async throws -> [T] {
        do {
            let radiusKm = radius / 1000  // raio em KM
            let rangeLat = radiusKm / 110.574
            let rangeLon = radiusKm / (111.320 * cos(center.latitude * .pi / 180))
            
            // Bound-box
            let latMin = center.latitude  - rangeLat
            let latMax = center.latitude  + rangeLat
            let lonMin = center.longitude - rangeLon
            let lonMax = center.longitude + rangeLon
            
            let snapshot = try await db.collection(collection)
                .whereField("latitude", isGreaterThanOrEqualTo: latMin)
                .whereField("latitude", isLessThanOrEqualTo:  latMax)
                .whereField("longitude", isGreaterThanOrEqualTo: lonMin)
                .whereField("longitude", isLessThanOrEqualTo:  lonMax)
                .getDocuments()
            
            let documents = snapshot.documents.compactMap{ doc -> T? in
                try? doc.data(as: T.self)
            }
            return documents
            
        } catch {
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func insertDocument(_ document: T, to collection: String) async throws -> DocumentReference {
        do{
            return try db.collection(collection).addDocument(from: document)
        }catch{
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func updateArrayField(_ value: String, field: String, to collection: String, for userId: String) async throws {
        do {
            let snapshot = try await db.collection(collection).whereField("id", isEqualTo: userId).limit(to: 1).getDocuments()
            guard let document = snapshot.documents.first else {
                throw FirestoreException.documentNotFound
            }
            
            try await document.reference.updateData([
                field: FieldValue.arrayUnion([value])
            ])
        } catch {
            NSLog("Error adding value to array field '\(field)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func updateStringDocumentByUUID(_ id: String, onField field: String, to newValue: String, in collection: String) async throws {
        do{
            let snapshot = try await db.collection(collection).whereField("id", isEqualTo: id).getDocuments()
            
            guard let documentToUpdate = snapshot.documents.first else { NSLog("No document found in with id: \(id)"); return }
            
            //Update the data
            try await documentToUpdate.reference.setData([field: newValue])
            NSLog("document update with new data: \(newValue)")
        }catch{
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func registerUser(_ document: some UserProtocol, to collection: String) async throws -> DocumentReference {
        do {
            return try db.collection(collection).addDocument(from: document)
        } catch {
            NSLog("Error adding documents to collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func updateIntDocumentByUUID(_ id: String, onField field: String, to newValue: Int, in collection: String) async throws {
        do{
            let snapshot = try await db.collection(collection).whereField("id", isEqualTo: id).getDocuments()
            
            guard let documentToUpdate = snapshot.documents.first else { NSLog("No document found in with id: \(id)"); return }
            
            //Update the data
            try await documentToUpdate.reference.setData([field: newValue])
            
        }catch{
            NSLog("Error fetching documents from collection '\(collection)': \(error.localizedDescription)")
            throw error
        }
    }
    
    func deleteUserAssociatedData(forUID uid: String) async throws {
        do {
            let collectionsToClean = ["insert collections here"]
            
            let batch = db.batch()
            var documentsFound = 0
            
            for collectionName in collectionsToClean {
                let query = try await db.collection(collectionName).whereField("userID", isEqualTo: uid).getDocuments()
                
                if query.documents.isEmpty {
                    NSLog("No documents found in collection '\(collectionName)' for user \(uid).")
                    continue
                }
                
                if !query.documents.isEmpty {
                    documentsFound += query.documents.count
                    query.documents.forEach { document in
                        batch.deleteDocument(document.reference)
                    }
                }
                
            }
            
            if documentsFound > 0 {
                try await batch.commit()
                NSLog("A total of \(documentsFound) documents deleted from collections for user\(uid).")
            } else {
                NSLog("No documents found for user \(uid) in none of the collections given.")
            }
        } catch {
            NSLog("Error deleting associated data of user \(uid): \(error.localizedDescription)")
            throw error
        }
    }
    
    func deleteFromArrayField(_ value: String, field: String, to collection: String, for userId: String) async throws {
        do {
            let snapshot = try await db.collection(collection).whereField("id", isEqualTo: userId).limit(to: 1).getDocuments()
            guard let document = snapshot.documents.first else {
                throw FirestoreException.documentNotFound
            }
            
            try await document.reference.updateData([
                field: FieldValue.arrayRemove([value])
            ])
        } catch {
            NSLog("Error adding value to array field '\(field)': \(error.localizedDescription)")
            throw error
        }
    }
}
