//
//  String.swift
//  Camaroes
//
//  Created by Tiago Prestes on 12/11/25.
//

import Foundation

extension Date {
    func toString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: self)
    }
}
