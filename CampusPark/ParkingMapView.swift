//
//  ParkingMapView.swift
//  CampusPark
//
//  Created by Shammah on 04/12/2026.
//

import SwiftUI
import MapKit
import SwiftData
import CoreLocation



struct ParkingMapView: View {
    @State private var useHybrid = false
    @State private var selectedCarRecord: ParkingRecord?
    
    @StateObject private var locationManager = LocationManager()
    
    @Query(sort: \ParkingRecord.savedAt, order: .reverse)
    private var parkingRecords: [ParkingRecord]
    
    let campus = CLLocationCoordinate2D(
        latitude: 25.29419,
        longitude: 55.47637
    )
    
    // Gets the latest saved car location
    private var carLocation: CLLocationCoordinate2D? {
        guard let record = parkingRecords.first(where: {
            $0.latitude != nil && $0.longitude != nil
        }),
              let latitude = record.latitude,
              let longitude = record.longitude else {
            return nil
        }
        
        return CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }
    // Displays the parking map and car location
    var body: some View {
        
        Map(
            initialPosition: .region(
                MKCoordinateRegion(
                    center: campus,                   span: MKCoordinateSpan(
                        latitudeDelta: 0.008,
                        longitudeDelta: 0.008
                    )
                )
            ),
            interactionModes: .all
        ) {
            if let record = parkingRecords.first(where: {
                $0.latitude != nil && $0.longitude != nil
            }),
               let latitude = record.latitude,
               let longitude = record.longitude {
                
                
                Annotation("My Car",
                           coordinate: CLLocationCoordinate2D(
                            latitude: latitude,
                            longitude: longitude
                           )) {
                               Button {
                                   selectedCarRecord = record
                               } label: {
                                   Image(systemName: "car.fill")
                                       .foregroundColor(.white)
                                       .padding(10)
                                       .background(.red, in: Circle())
                               }
                               .buttonStyle(.plain)
                           }
                
                
            }
            
  // Shows the three demo parking areas
            Marker("Parking Area A (Demo)",
                   systemImage: "parkingsign.circle.fill",
                   coordinate: campus)
            .tint(.blue)
            
            Marker("Parking Area B (Demo)",
                   systemImage: "parkingsign.circle.fill",
                   coordinate: CLLocationCoordinate2D(
                    latitude: 25.2948,
                    longitude: 55.4769))
            .tint(.green)
            
            Marker("Parking Area C (Demo)",
                   systemImage: "parkingsign.circle.fill",
                   coordinate: CLLocationCoordinate2D(
                    latitude: 25.2936,
                    longitude: 55.4758))
            .tint(.orange)
            
        }
        
        .mapStyle(useHybrid ? .hybrid : .standard)
        .mapControls {
            MapCompass()
            MapPitchToggle()
            MapUserLocationButton()
        }
        .navigationTitle("Parking Map")
        
        
        .sheet(item: $selectedCarRecord) { record in
            NavigationStack {
                ParkingDetailView(record: record)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                selectedCarRecord = nil
                            }
                        }
                    }
            }
        }
        
        .onAppear {
            locationManager.requestPermission()
        }
        
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(useHybrid ? "Standard" : "Hybrid") {
                    useHybrid.toggle()
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                if let carLocation = carLocation {
                    Button("Directions") {
                        let destination = MKMapItem(
                            placemark: MKPlacemark(
                                coordinate: carLocation
                            )
                        )
                        
                        destination.name = "My Car"
                        
                        destination.openInMaps(
                            launchOptions: [
                                MKLaunchOptionsDirectionsModeKey:
                                    MKLaunchOptionsDirectionsModeWalking
                            ]
                        )
                    }
                }
            }
        }
    }
}


