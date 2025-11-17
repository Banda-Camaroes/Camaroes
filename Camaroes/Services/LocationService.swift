//
//  LocationService.swift
//  Camaroes
//
//  Created by Tiago Prestes on 07/11/25.
//

import Foundation
import CoreLocation

class LocationService: NSObject, CLLocationManagerDelegate, ObservableObject {
    private let manager = CLLocationManager()
    
    @Published var isAuthorized: Bool = false
    @Published var location: CLLocation?
    @Published var onSignificantLocationUpdate: ((CLLocation) -> Void)?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.distanceFilter = 30 // Distância mínima que precisa se mover para chamar didUpdateLocation()
    }
    
    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }
    
    // Tracking contínuo da localização do usuário
    func startUpdatingLocation() {
        if manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse {
            manager.startUpdatingLocation()
            isAuthorized = true
        } else {
            isAuthorized = false
            requestAuthorization()
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            isAuthorized = true
            manager.requestLocation()
            DispatchQueue.main.async {
                self.location = manager.location
            }
            break
            
        case .denied, .restricted:
            isAuthorized = false
            break
            
        case .notDetermined:
            isAuthorized = false
            break
            
        default:
            fatalError("Unknown authorization status: \(manager.authorizationStatus)")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // the most recent location update is at the end of the array (Apple Docs)
        guard let updatedLocation = locations.last else { return }
        location = updatedLocation
        onSignificantLocationUpdate?(updatedLocation)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        // MARK: Airplane mode etc.
        print("Error: \(error.localizedDescription)")
    }
    
}
