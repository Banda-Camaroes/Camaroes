//
//  TabBarButton.swift
//  MeioFio
//
//  Created by Joje on 24/11/25.
//

import SwiftUI

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {

                if isSelected {
                    Capsule()
                        .fill(.opacity(0.2))
                        .frame(width: 90, height: 54)
                }
                
                VStack(spacing: 4) {
                    Image(systemName: icon)
                        .font(.system(size: 20))
                    
                    Text(title)
                        .font(.caption2)
                        .fontWeight(isSelected ? .semibold : .regular)
                }
                .foregroundStyle(isSelected ? Color("AppOrange") : .primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

