//
//  SchoolDirectoryView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation
import SwiftUI
import FirebaseFirestore


struct SchoolDirectoryView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var searchText = ""
    @State private var selectedSchool: School?
    @State private var showSchoolDetail = false
    
    var filteredSchools: [School] {
        if searchText.isEmpty {
            return firebaseService.schools
        } else {
            return firebaseService.schools.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                ($0.contactPerson?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.textTertiary)
                        
                        TextField("Search schools or contacts...", text: $searchText)
                            .font(Typography.body)
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.textTertiary)
                            }
                        }
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    // Schools List
                    if firebaseService.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.brandPrimary)
                        Spacer()
                    } else if filteredSchools.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "building.2")
                                .font(.system(size: 60))
                                .foregroundColor(.textTertiary)
                            
                            Text("No Schools Found")
                                .font(Typography.title2)
                                .foregroundColor(.textPrimary)
                            
                            Text("Try adjusting your search")
                                .font(Typography.body)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.horizontal, 40)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredSchools) { school in
                                    SchoolCard(school: school)
                                        .onTapGesture {
                                            selectedSchool = school
                                            showSchoolDetail = true
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }
                }
            }
            .navigationTitle("School Directory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        firebaseService.fetchSchools()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                firebaseService.fetchSchools()
            }
            .sheet(isPresented: $showSchoolDetail) {
                if let school = selectedSchool {
                    SchoolDetailView(school: school)
                }
            }
        }
    }
}

// MARK: - School Card
struct SchoolCard: View {
    let school: School
    
    var body: some View {
        HStack(spacing: 16) {
            // School Icon
            ZStack {
                Circle()
                    .fill(Color.brandPrimary.opacity(0.1))
                    .frame(width: 56, height: 56)
                
                Image(systemName: "building.2.fill")
                    .font(.title2)
                    .foregroundColor(.brandPrimary)
            }
            
            // School Info
            VStack(alignment: .leading, spacing: 6) {
                Text(school.name)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                if let address = school.address {
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .font(.caption2)
                        Text(address)
                            .font(Typography.caption2)
                    }
                    .foregroundColor(.textTertiary)
                }
                
                if let contactPerson = school.contactPerson {
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill")
                            .font(.caption2)
                        Text(contactPerson)
                            .font(Typography.caption2)
                    }
                    .foregroundColor(.textTertiary)
                }
            }
            
            Spacer()
            
            // Equipment Count Placeholder
            HStack(spacing: 4) {
                Image(systemName: "cube.box.fill")
                    .font(.caption2)
                Text("\(equipmentCount) items")
                    .font(Typography.caption2)
            }
            .foregroundColor(.brandPrimary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.brandPrimary.opacity(0.1))
            .cornerRadius(12)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
    }
    
    private var equipmentCount: Int {
        // This would be fetched from Firebase - placeholder
        return Int.random(in: 5...20)
    }
}

// MARK: - School Detail View
struct SchoolDetailView: View {
    let school: School
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var schoolEquipment: [Equipment] = []
    @State private var isLoading = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 100, height: 100)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "building.2.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text(school.name)
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 24)
                        .padding(.horizontal, 20)
                        .background(Color.white)
                        .cornerRadius(28)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Contact Info Card
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Contact Information")
                                .font(Typography.headline)
                                .foregroundColor(.textPrimary)
                            
                            if let contactPerson = school.contactPerson {
                                DetailRow(icon: "person.fill", title: "Contact Person", value: contactPerson)
                            }
                            
                            if let contactEmail = school.contactEmail {
                                DetailRow(icon: "envelope.fill", title: "Email", value: contactEmail)
                            }
                            
                            if let contactPhone = school.contactPhone {
                                DetailRow(icon: "phone.fill", title: "Phone", value: contactPhone)
                            }
                            
                            if let address = school.address {
                                DetailRow(icon: "location.fill", title: "Address", value: address)
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Equipment at this school
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Equipment at this school")
                                .font(Typography.headline)
                                .foregroundColor(.textPrimary)
                            
                            if isLoading {
                                HStack {
                                    Spacer()
                                    ProgressView()
                                    Spacer()
                                }
                                .padding()
                            } else if schoolEquipment.isEmpty {
                                HStack {
                                    Spacer()
                                    Text("No equipment at this school")
                                        .font(Typography.body)
                                        .foregroundColor(.textSecondary)
                                    Spacer()
                                }
                                .padding()
                            } else {
                                ForEach(schoolEquipment.prefix(5)) { equipment in
                                    EquipmentRow(equipment: equipment)
                                    if equipment.id != schoolEquipment.prefix(5).last?.id {
                                        Divider()
                                    }
                                }
                                
                                if schoolEquipment.count > 5 {
                                    Text("+ \(schoolEquipment.count - 5) more items")
                                        .font(Typography.caption1)
                                        .foregroundColor(.brandPrimary)
                                        .padding(.top, 8)
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("School Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.subheadline)
                            Text("Back")
                        }
                        .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadSchoolEquipment()
            }
        }
    }
    
    private func loadSchoolEquipment() {
        isLoading = true
        firebaseService.db.collection("equipment")
            .whereField("owningSchool", isEqualTo: school.name)
            .getDocuments { snapshot, error in
                if let documents = snapshot?.documents {
                    schoolEquipment = documents.compactMap { document in
                        let data = document.data()
                        return Equipment(
                            id: document.documentID,
                            name: data["name"] as? String ?? "",
                            description: data["description"] as? String ?? "",
                            category: data["category"] as? String ?? "",
                            serialNumber: data["serialNumber"] as? String ?? "",
                            owningSchool: data["owningSchool"] as? String ?? "",
                            status: EquipmentStatus(rawValue: data["status"] as? String ?? "available") ?? .available,
                            imageUrl: data["imageUrl"] as? String 
                        )
                    }
                }
                isLoading = false
            }
    }
}

// MARK: - Equipment Row for School Detail
struct EquipmentRow: View {
    let equipment: Equipment
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "cube.box.fill")
                .font(.subheadline)
                .foregroundColor(.brandPrimary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(equipment.name)
                    .font(Typography.subheadline)
                    .foregroundColor(.textPrimary)
                
                Text(equipment.description)
                    .font(Typography.caption2)
                    .foregroundColor(.textTertiary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            StatusBadge(status: equipment.status)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Detail Row (Reusable)
struct SchoolDetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.brandPrimary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typography.caption2)
                    .foregroundColor(.textTertiary)
                Text(value)
                    .font(Typography.body)
                    .foregroundColor(.textPrimary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    SchoolDirectoryView()
}
