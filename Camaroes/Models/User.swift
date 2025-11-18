//
//  User.swift
//  Camaroes
//
//  Created by Joje on 12/11/25.
//

import Foundation

struct User: UserProtocol {
    
    var id: String
    var userName: String
    var email: String
    var archivedMemories: [String]
    
    init(id: String, userName: String, email: String) {
        self.id = id
        self.userName = userName
        self.email = email
        self.archivedMemories = []
    }
}
