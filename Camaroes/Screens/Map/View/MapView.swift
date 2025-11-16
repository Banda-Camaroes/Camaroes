//
//  MapView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 15/11/25.
//

import SwiftUI
import CoreLocation
import MapKit

struct MapView: View {
    @StateObject private var viewModel = MapViewModel()
    
    var body: some View {
//        let center = CLLocationCoordinate2D(latitude: -25.50300, longitude: -49.26660)
        
        Map(position: $viewModel.camera) {
            UserAnnotation()
            
            ForEach(viewModel.availableMemories) { memory in
                let coordinate = CLLocationCoordinate2D(latitude: memory.latitude, longitude: memory.longitude)
                Annotation("", coordinate: coordinate) {
                    MemoryMarker(isAvailable: true, onTap: viewModel.onTapAvailableMemory)
                }
            }
            
            ForEach(viewModel.unavailableMemories) { memory in
                let coordinate = CLLocationCoordinate2D(latitude: memory.latitude, longitude: memory.longitude)
                Annotation("", coordinate: coordinate) {
                    MemoryMarker(isAvailable: false, onTap: viewModel.onTapUnavailableMemory)
                }
            }
            
        }
        .mapControls {
            MapUserLocationButton()
        }
        .task() {
            do {
                try await viewModel.loadMemoriesByGeospatialRange()
            } catch {
                // Caso falhe, fazer um fallback e mostrar mensagem de erro na tela.
                print(error.localizedDescription)
            }
            
        }
    }
}

#Preview {
    MapView()
}
