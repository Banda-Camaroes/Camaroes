//
//  MemoryOverlay.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import CoreLocation

struct NearMemoryOverlay: View {
    var memory: Memory
    var onButtonTap: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            
            Text(memory.title)
                .font(.headline.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(memory.description)
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("Assinado: \(memory.username)")
                .font(.callout)
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            RoundedButton(
                type: .filled,
                label: "Okay",
                onButtonTap: onButtonTap
            )
            
        }
        .frame(width: 300)
        .padding(24)
        .glassEffect(.regular, in: .rect(cornerRadius: 34))
    }
    
}

#Preview {
    NearMemoryOverlay(
        memory: Memory(
            title: "asd",
            description: "asd",
            userId: "asd",
            username: "asd",
            coordinates: CLLocationCoordinate2D(latitude: 10, longitude: 10)
        )) {
            print("hey")
        }
}
