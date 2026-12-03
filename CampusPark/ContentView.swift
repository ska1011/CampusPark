import SwiftUI
import MapKit
import SwiftData
import Combine
import UserNotifications

struct ContentView: View {
    
    @State private var showSplash = true
    @State private var seconds = 0
    
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        
        ZStack {
            
            if showSplash {
                SplashView()
            } else {
                MainTabView()
            }
            
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .onReceive(timer) { _ in
            
            if showSplash {
                seconds += 1
                
                if seconds >= 3 {
                    showSplash = false
                }
            }
        }
    }
}

// MARK: - Main Navigation

struct MainTabView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    var body: some View {
        
        TabView {
            
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            
            NavigationStack {
                ParkingMapView()
            }
            .tabItem {
                Image(systemName: "map")
                Text("Map")
            }
            
            NavigationStack {
                ParkingHistoryView()
            }
            .tabItem {
                Image(systemName: "clock")
                Text("History")
            }
            
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Image(systemName: "gearshape.fill")
                Text("Settings")
            }
        }
        .tint(.blue)
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

