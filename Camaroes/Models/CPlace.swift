//
//  CPlace.swift
//  Camaroes
//
//  Created by Tiago Prestes on 12/11/25.
//

import Foundation
import CoreLocation
import FirebaseFirestore

struct CPlace: Identifiable, Codable {
    @DocumentID var id: String?
    let latitude: Double
    let longitude: Double
}
