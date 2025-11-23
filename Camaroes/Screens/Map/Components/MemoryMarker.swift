//
//  MemoryMarker.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import CoreLocation

struct MemoryMarker: View {
    var isAvailable: Bool
    var onTap: () -> Void
    
    @State var hasRead: Bool = false
    
    private var pinIcon: String {
        if !isAvailable { return "lock.fill" }
        return hasRead ? "envelope.open.fill" : "envelope.fill"
    }
    
    var body: some View {
        Button {
            withAnimation { hasRead = true }
            onTap()
        } label: {
            pin
        }
        .buttonStyle(.plain)
    }
    
    var pin: some View {
        ZStack {
            Image(isAvailable ? .orangePin : .purplePin)
                .resizable()
                .frame(width: 45, height: 65)
            
            Image(systemName: pinIcon)
                .foregroundStyle(isAvailable ? .appOrange2 : .appPurple2)
                .offset(y: -11)
        }
        
    }
}

#Preview {
    MemoryMarker(isAvailable: true) {
        print("hey")
    }
}
