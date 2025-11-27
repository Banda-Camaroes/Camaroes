//
//  CustomTabBar.swift
//  MeioFio
//
//  Created by Joje on 24/11/25.
//

import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let showActionButton: Bool
    let onActionButtonTap: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {

            HStack(spacing: 0) {
                TabBarButton(
                    icon: "archivebox.fill",
                    title: "Registros",
                    isSelected: selectedTab == 1,
                    action: { selectedTab = 1 }
                )
                
                TabBarButton(
                    icon: "map.fill",
                    title: "Mapa",
                    isSelected: selectedTab == 0,
                    action: { selectedTab = 0 }
                )
            }
            .frame(width: 202, height: 62)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            

            Spacer()
                .frame(width: 91)
            

            if showActionButton {
                Button(action: onActionButtonTap) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(Color("AppOrange"))
                                .shadow(color: Color("AppOrange").opacity(0.4), radius: 10, x: 0, y: 4)
                        )
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showActionButton)
    }
}
