import Foundation
import SwiftUI
import SwiftData

// Allows the user to save their car's parking location
struct SaveMyCarView: View {
    
    
    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true
    
    @AppStorage("favoriteParkingArea")
    private var favoriteParkingArea = "Parking Area A"
    
    @StateObject private var locationManager = LocationManager()
    @Environment(\.modelContext) private var modelContext
    
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var selectedArea = "Parking Area A"
    @State private var spotNumber = ""
    @State private var setReminder = false
    @State private var reminderTime: String = "1 hour"
    
    let parkingAreas = [
        "Parking Area A",
        "Parking Area B",
        "Parking Area C"
    ]
    let reminderOptions = [
        "30 minutes",
        "1 hour",
        "2 hours"
    ]
    
    var body: some View {
        
        Form {
            
            Section("Parking Area") {
                
                Picker("Choose Parking Area", selection: $selectedArea) {
                    
                    ForEach(parkingAreas, id: \.self) { area in
                        Text(area)
                    }
                }
            }
            
            Section("Parking Details") {
                
                TextField("Spot Number / Note (Optional)",
                          text: $spotNumber)
            }
            Section("Reminder") {
                Toggle("Set Reminder", isOn: $setReminder)
                    .disabled(!notificationsEnabled)
                
                if setReminder && notificationsEnabled {
                    Picker("Remind Me After", selection: $reminderTime) {
                        ForEach(reminderOptions, id: \.self) { option in
                            Text(option)
                        }
                    }
                }
            }
            Section {
                
                
                Button("Save My Car") {
                    
                    if let location = locationManager.currentLocation {
                        
                        let newRecord = ParkingRecord(
                            parkingArea: selectedArea,
                            spotNumber: spotNumber,
                            reminderEnabled: setReminder && notificationsEnabled,
                            latitude: location.latitude,
                            longitude: location.longitude
                        )
                        // Saves the parking details and current location
                        modelContext.insert(newRecord)
                        if setReminder && notificationsEnabled {
                            var minutes = 60
                            
                            if reminderTime == "30 minutes" {
                                minutes = 30
                            } else if reminderTime == "2 hours" {
                                minutes = 120
                            }
                            // Schedules a notification to remind the user
                            ReminderManager.scheduleReminder(
                                minutes: minutes,
                                parkingArea: selectedArea,
                                spotNumber: spotNumber
                            )
                        }
                        
                        alertMessage = "Your parking location was saved."
                        
                    } else {
                        
                        locationManager.requestCurrentLocation()
                        
                        alertMessage = "Location is not ready. Please try again."
                    }
                    
                    showAlert = true
                }
                
                
            }
        }
        
        .navigationTitle("Save My Car")
        .onAppear {
            selectedArea = favoriteParkingArea
            locationManager.requestCurrentLocation()
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("CampusPark"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

