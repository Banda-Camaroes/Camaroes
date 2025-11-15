//
//  SearchService.swift
//  POC
//
//  Created by Tiago Prestes on 11/11/25.
//


import FirebaseFirestore
import CoreLocation

struct SearchService {
    
    let db = Firestore.firestore()
    
    func searchWithin300m(center: CLLocationCoordinate2D,
                          completion: @escaping ([CPlace]) -> Void) {
        
        let radiusKm = 0.3  // 300m
        let rangeLat = radiusKm / 110.574
        let rangeLon = radiusKm / (111.320 * cos(center.latitude * .pi / 180))
        
        let latMin = center.latitude  - rangeLat
        let latMax = center.latitude  + rangeLat
        let lonMin = center.longitude - rangeLon
        let lonMax = center.longitude + rangeLon
        
        db.collection("places")
            .whereField("latitude", isGreaterThanOrEqualTo: latMin)
            .whereField("latitude", isLessThanOrEqualTo:  latMax)
            .whereField("longitude", isGreaterThanOrEqualTo: lonMin)
            .whereField("longitude", isLessThanOrEqualTo:  lonMax)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Erro Firestore:", error)
                    completion([])
                    return
                }
                
                // Filtrar falsos positivos com cálculo de distância real
                let centerLocation = CLLocation(latitude: center.latitude, longitude: center.longitude)
                
                let matches = snapshot?.documents.filter { doc in
                    guard let lat = doc.get("latitude") as? Double,
                          let lng = doc.get("longitude") as? Double else { return false }
                    
                    let point = CLLocation(latitude: lat, longitude: lng)
                    let distance = centerLocation.distance(from: point) // metros
                    print("id:", doc.documentID, "→", distance, "m")
                    
                    return distance <= 300 //filtro final real
                } ?? []
                
                let places: [CPlace] = matches.compactMap { doc in
                    return try? doc.data(as: CPlace.self)
                }
                
                completion(places)
            }
    }
}
