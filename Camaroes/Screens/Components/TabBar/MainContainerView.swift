//
//  MainContainerView.swift
//  MeioFio
//
//  Created by Joje on 24/11/25.
//

import SwiftUI

struct MainContainerView: View {
    @State private var selectedTab = 0
    @StateObject private var mapViewModel = MapViewModel()
    
    var body: some View {
        ZStack {

            Group {
                if selectedTab == 0 {
                    MapView(viewModel: mapViewModel)
                } else {
                    ProfileView()
                }
            }
            .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom) {
            CustomTabBar(
                selectedTab: $selectedTab,
                showActionButton: selectedTab == 0,
                onActionButtonTap: mapViewModel.onTapActionButton
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
    }
}
