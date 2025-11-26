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
    @ObservedObject var viewModel: MapViewModel
    
    var body: some View {
        Map(position: $viewModel.camera) {
            UserAnnotation()
            
            ForEach(viewModel.availableMemories) { memory in
                let coordinate = CLLocationCoordinate2D(latitude: memory.latitude, longitude: memory.longitude)
                Annotation("", coordinate: coordinate) {
                    MemoryMarker(isAvailable: true) { viewModel.onTapAvailableMemory(memory) }
                        .transition(.blurReplace)
                }
            }
            
            ForEach(viewModel.unavailableMemories) { memory in
                let coordinate = CLLocationCoordinate2D(latitude: memory.latitude, longitude: memory.longitude)
                Annotation("", coordinate: coordinate) {
                    MemoryMarker(isAvailable: false) { viewModel.onTapUnavailableMemory() }
                        .transition(.blurReplace)
                }
            }
        }
        .mapControls {
            MapCompass()
            MapUserLocationButton()
        }
        // Overlay de memórias
        .overlay(alignment: .center) {
            if viewModel.isOverlayVisible {
                Color.black.opacity(0.2).ignoresSafeArea()
                
                if let index = viewModel.clickedMemoryIndex {
                    NearMemoryOverlay(
                        memory: $viewModel.availableMemories[index],
                        onButtonTap: viewModel.dismissOverlay,
                        onSave: { mem in await viewModel.handleMemoryArchive(mem) }
                    )
                    .transition(.asymmetric(insertion: .scale, removal: .opacity))
                } else if viewModel.isAddingMemory {
                    CreateMemoryOverlay(
                        titleText: $viewModel.titleText,
                        descriptionText: $viewModel.descriptionText,
                        onAdd: {
                            Task { await viewModel.createMemory()  }
                            print()
                        },
                        onCancel: viewModel.dismissOverlay
                    )
                    .transition(.opacity)
                } else {
                    DistantMemoryOverlay(onButtonTap: viewModel.dismissOverlay)
                        .transition(.asymmetric(insertion: .scale, removal: .opacity))
                }
            }
        }

        .overlay(alignment: .top) {
            if viewModel.isToastVisible, let error = viewModel.toastError {
                Toast(type: .failure, label: error.readableDescription)
                    .offset(y: -100)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 48)
                    .transition(.move(edge: .top))
            }
        }
    }
}


