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
    var onSave: () -> Void = {}
    
    @State private var hasSaved = false
    
    var body: some View {
        VStack(spacing: 16) {
            
            HStack(alignment: .center) {
                Text(memory.title)
                    .font(.headline.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    onSave()
                    withAnimation { hasSaved.toggle() }
                } label: {
                    Image(systemName: hasSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 20))
                        .fontWeight(.semibold)
                        .foregroundStyle(.appOrange)
                }
            }
            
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
