//
//  MemoryMarker.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import CoreLocation

struct MemoryMarker: View {
    private let size: CGFloat = 52
    
    var isAvailable: Bool
    var onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            memoryBlur
        }
        .buttonStyle(.plain)
    }
    
    var memoryBlur: some View {
        Circle()
            .frame(width: size, height: size)
            .foregroundStyle(
                RadialGradient(
                    colors: [
                        isAvailable ? .appOrange.opacity(0.4) : .appPurple.opacity(0.4),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: size
                )
            )
    }
}

#Preview {
    MemoryMarker(isAvailable: true) {
        print("hey")
    }
}
