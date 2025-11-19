//
//  MemoryProtocol.swift
//  Camaroes
//
//  Created by Tiago Prestes on 12/11/25.
//

import Foundation

protocol MemoryProtocol: Identifiable, Codable, Hashable {
    var id: String { get }
    var userId: String { get set }
    var username: String { get set }
    var description: String { get set }
    var createdAt: String { get set }
    var latitude: Double { get set }
    var longitude: Double { get set }
}
