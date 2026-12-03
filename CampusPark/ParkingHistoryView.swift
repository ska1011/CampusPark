
import SwiftUI
import SwiftData
import Foundation

// Displays the user's saved parking history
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
        "Parking Area C"]
    
    // Filters parking records based on the search text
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
            // Displays each saved parking record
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
            // Deletes a parking record from history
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

