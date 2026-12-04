//
//  MainTabView.swift
//  LEP IOS
//

import SwiftUI

struct MainTabView: View {
    var onSignOut: (() -> Void)? = nil

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            MedicationScannerView()
                .tabItem {
                    Label("Medication", systemImage: "pills")
                }

            BloodSugarLogView()
                .tabItem {
                    Label("Blood Sugar", systemImage: "drop")
                }

            FilterView()
                .tabItem {
                    Label("History", systemImage: "folder")
                }

            ProfileView(onSignOut: onSignOut)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.square")
                }
        }
        .tint(primaryGreen)
    }
}

#Preview {
    MainTabView()
}
