//
//  SplashView.swift
//  CampusPark
//
//  Created by Shammah on 04/12/2026.
//

import Foundation
import SwiftUI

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
