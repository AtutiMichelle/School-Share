//
//  ContentView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var isLoggedIn = false
    
    var body: some View {
        Group {
            if isLoggedIn {
                MainTabView()  // ← Changed from DashboardView()
            } else {
                LoginView()
            }
        }
        .onAppear {
            checkAuthStatus()
        }
    }
    
    private func checkAuthStatus() {
        if Auth.auth().currentUser != nil {
            isLoggedIn = true
        }
    }
}

#Preview {
    ContentView()
}
