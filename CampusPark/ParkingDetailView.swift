//
//  ParkingDetailView.swift
//  CampusPark
//
//  Created by Shammah on 02/12/2026.
//


import SwiftUI

// MARK: - Parking Details
struct ParkingDetailView: View {

    let record: ParkingRecord

    var body: some View {
        Form {
            Section("Parking Information") {
                LabeledContent("Parking Area", value: record.parkingArea)

                LabeledContent(
                    "Spot Number / Note",
                    value: record.spotNumber.isEmpty ? "Not provided" : record.spotNumber
                )
            }

            Section("Date and Time") {
                LabeledContent {
                    Text(record.savedAt, style: .date)
                } label: {
                    Text("Date")
                }

                LabeledContent {
                    Text(record.savedAt, style: .time)
                } label: {
                    Text("Time")
                }
            }

            Section("Reminder") {
                LabeledContent(
                    "Reminder",
                    value: record.reminderEnabled ? "Enabled" : "Disabled"
                )
            }
        }
        .navigationTitle("Parking Details")
    }
}
