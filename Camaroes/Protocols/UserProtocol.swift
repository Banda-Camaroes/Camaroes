//
//  UserProtocol.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation

protocol UserProtocol: Identifiable, Codable {
    
    var id: String { get }
    var userName: String { get set }
    var email: String { get set }
    var archivedMemories: [String] { get set }
    
}
