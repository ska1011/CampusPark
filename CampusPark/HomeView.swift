//
//  HomeView.swift
//  CampusPark
//
//  Created by Shammah on 04/12/2026.
//

import Foundation
import SwiftUI
import SwiftData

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


