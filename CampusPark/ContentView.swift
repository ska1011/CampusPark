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


// MARK: - Splash Screen

struct SplashView: View {
    
    var body: some View {
        
        ZStack {
            
            Color.blue.opacity(0.10)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                Image(systemName: "car.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("CampusPark")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.blue)
                
                Text("HCT Sharjah Parking Finder")
                    .font(.headline)
                    .foregroundColor(.gray)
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


// MARK: - Home Screen

struct HomeView: View {
    
    var body: some View {
        
        ZStack {
            
            Color.blue.opacity(0.05)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20) {
                
                Text("Good morning,")
                    .font(.title3)
                
                Text("HCT Student!")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.blue)
                
                Text("Easily save, find and remember your parking location on campus.")
                    .foregroundColor(.gray)
                
                Spacer()
                
                NavigationLink(destination: SaveMyCarView()) {
                    
                    HStack {
                        Image(systemName: "car.fill")
                        Text("Save My Car")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                NavigationLink(destination: ParkingMapView()) {
                    
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                        Text("Find My Car")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding()
                    .background(Color.blue.opacity(0.15))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
                
                NavigationLink(destination: SaveMyCarView()) {
                    
                    HStack {
                        Image(systemName: "bell.fill")
                        Text("Set Reminder")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding()
                    .background(Color.blue.opacity(0.15))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("CampusPark")
    }
}


// MARK: - Parking Map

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
            
            // Parking Areas (Demo Locations)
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


// MARK: - Save My Car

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
                        
                        modelContext.insert(newRecord)
                        if setReminder && notificationsEnabled {
                            var minutes = 60
                            
                            if reminderTime == "30 minutes" {
                                minutes = 30
                            } else if reminderTime == "2 hours" {
                                minutes = 120
                            }
                            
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


// MARK: - Parking History



struct ParkingHistoryView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \ParkingRecord.savedAt, order: .reverse)
    private var parkingRecords: [ParkingRecord]
    
    @State private var searchText = ""
    
    @State private var showEdit = false
    
    @State private var selectedRecord: ParkingRecord?
    
    @State private var editedArea = "Parking Area A"
    @State private var editedNote = ""
    @State private var showDeleteConfirmation = false
    @State private var recordsToDelete: [ParkingRecord] = []
    
    let parkingAreas = [
        "Parking Area A",
        "Parking Area B",
        "Parking Area C"
    ]
    private var filteredRecords: [ParkingRecord] {
        if searchText.isEmpty {
            return parkingRecords
        }
        
        return parkingRecords.filter { record in
            record.parkingArea.localizedCaseInsensitiveContains(searchText) ||
            record.spotNumber.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        
        List {
            
            if parkingRecords.isEmpty {
                Text("No parking records yet.")
                    .foregroundColor(.gray)
            }
            
            ForEach(filteredRecords) { record in
                HStack {
                    NavigationLink(destination: ParkingDetailView(record: record)) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(record.parkingArea)
                                .font(.headline)

                            
                            if !record.spotNumber.isEmpty {
                                Text(record.spotNumber)
                                    .foregroundColor(.gray)
                            }
                            if record.reminderEnabled {
                                Label("Reminder set", systemImage: "bell.fill")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            Text(record.savedAt, style: .date)
                            Text(record.savedAt, style: .time)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    Button {
                        selectedRecord = record
                        editedArea = record.parkingArea
                        editedNote = record.spotNumber
                        showEdit = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            .onDelete(perform: deleteRecords)
        }
        .navigationTitle("Parking History")
        .searchable(text: $searchText, prompt: "Search parking area or note")
        .sheet(isPresented: $showEdit) {
            
            NavigationStack {
                
                Form {
                    
                    Picker("Parking Area", selection: $editedArea) {
                        ForEach(parkingAreas, id: \.self) { area in
                            Text(area)
                        }
                    }
                    
                    TextField("Spot Number / Note",
                              text: $editedNote)
                    
                    Button("Save Changes") {
                        selectedRecord?.parkingArea = editedArea
                        selectedRecord?.spotNumber = editedNote
                        showEdit = false
                    }
                }
                .navigationTitle("Edit Parking")
            }
        }
        
        .alert("Delete Parking?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                withAnimation {
                    recordsToDelete.forEach(modelContext.delete)
                }
                recordsToDelete = []
            }
            
            Button("Cancel", role: .cancel) {
                recordsToDelete = []
            }
        } message: {
            Text("Are you sure you want to delete this parking record?")
        }
    }
    
    private func deleteRecords(offsets: IndexSet) {
        recordsToDelete = offsets.map { filteredRecords[$0] }
        showDeleteConfirmation = true
    }
    
}

// MARK: - Settings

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
