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
    
    var authorizationStatus: CLAuthorizationStatus?
    var location: CLLocation?
    
    override init() {
        super.init()
        manager.delegate = self
    }
    
    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
            DispatchQueue.main.async {
                self.location = manager.location
            }
            break
            
        case .denied, .restricted:
            break
            
        case .notDetermined:
            break
            
        @unknown default:
            fatalError("Unknown authorization status: \(manager.authorizationStatus)")
        }
        
        authorizationStatus = manager.authorizationStatus
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // the most recent location update is at the end of the array (Apple Docs)
        guard let updatedLocation = locations.last else { return }
        
        if location !== updatedLocation {
            DispatchQueue.main.async {
                self.location = updatedLocation
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        // MARK: Airplane mode etc.
        print("Error: \(error.localizedDescription)")
    }
    
}
