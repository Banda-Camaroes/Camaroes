//
//  MapView.swift
//  POC
//
//  Created by Tiago Prestes on 11/11/25.
//

import SwiftUI
import MapKit

struct MapView3: View {
    
    var authVM = LoginViewModel()
    var searchService = SearchService()
    var locationService = LocationService()
    let center = CLLocationCoordinate2D(latitude: -25.498687504651397, longitude: -49.26591550793971)
    @State var places: [CPlace] = []
    @State var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    //  @State var camera: MapCameraPosition = .automatic
    
    
    var body: some View {
        
        
        Map() {
            UserAnnotation()
            
            MapCircle(center: center, radius: 300)
                .foregroundStyle(.cyan.opacity(0.2))
            
            ForEach(places) { place in
                let coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
                Marker(place.id ?? "asdf", coordinate: coordinate)
            }
            
        }
        
        .onAppear() {
            searchService.searchWithin300m(center: center) { docs in
                places = docs
                //        let region = MKCoordinateRegion(center: center, latitudinalMeters: 300, longitudinalMeters: 300)
                //        camera = .region(region)
            }
        }
        .safeAreaInset(edge: .top) {
            Button {
                authVM.signOut()
            } label: {
                Text("Logout")
            }
            
        }
        
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MapView()
}
