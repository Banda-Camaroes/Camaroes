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
    var body: some View {
        @StateObject var viewModel = MapViewModel()
        
//        let center = CLLocationCoordinate2D(latitude: -25.50300, longitude: -49.26660)
        
        Map(position: $viewModel.camera) {
            UserAnnotation()
        }
    }
}

#Preview {
    MapView()
}
