//
//  SettingsView.swift
//  CampusPark
//
//  Created by Shammah on 04/12/2026.
//


import SwiftUI
import UserNotifications

struct SettingsView: View {
    
    @AppStorage("favoriteParkingArea")
    private var favoriteParkingArea = "Parking Area A"
    
    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true
    
    @AppStorage("notificationPermissionDenied")
    private var notificationPermissionDenied = false
    
    @AppStorage("isDarkMode")
    private var isDarkMode = false
    
    let parkingAreas = [
        "Parking Area A",
        "Parking Area B",
        "Parking Area C"
    ]
    
    var body: some View {
        
        Form {
            
            Section("Parking Preferences") {
                
                Picker("Favorite Parking Area",
                       selection: $favoriteParkingArea) {
                    
                    ForEach(parkingAreas, id: \.self) { area in
                        Text(area)
                    }
                }
            }
            
            Section("App Preferences") {
                
                
                Toggle("Notifications", isOn: $notificationsEnabled)
                    .disabled(notificationPermissionDenied)
                    .task {
                        let settings = await UNUserNotificationCenter.current().notificationSettings()
                        notificationPermissionDenied = settings.authorizationStatus == .denied
                        
                        if notificationPermissionDenied {
                            notificationsEnabled = false
                        }
                    }
                
                if notificationPermissionDenied {
                    Text("Notification permission denied. Please enable it in iPhone Settings.")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                Toggle("Dark Mode", isOn: $isDarkMode)
                
            }
        }
        .navigationTitle("Settings")
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}
