//
//  LocationManager.swift
//  CampusPark
//
//  Created by Shammah on 09/11/2026.
//

import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject,CLLocationManagerDelegate {
    
   private let manager = CLLocationManager()
    
   @Published var currentLocation: CLLocationCoordinate2D?
    
    override init() {
        super.init()
        manager.delegate = self
    }
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }
    func requestCurrentLocation() {
        if manager.authorizationStatus == .authorizedWhenInUse ||
           manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        } else {
            requestPermission()
        }
    }

    func locationManager(_ manager: CLLocationManager,
        didChangeAuthorization status: CLAuthorizationStatus) {
        
        switch status {

    case .notDetermined:
    print("Location permission: not determined.")

    case .restricted, .denied:
    print("Location permission: denied/restricted.")

    case .authorizedWhenInUse, .authorizedAlways:
    print("Location permission: granted.")
            manager.requestLocation()

        @unknown default:
        print("Unknown authorization status.")
            
        }
    }
    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            currentLocation = location.coordinate
        }
    }

        func locationManager(_ manager: CLLocationManager,
           didFailWithError error: Error) {
            print("Location error: \(error.localizedDescription)")
        }

        }

