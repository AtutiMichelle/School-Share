//
//  EquipmentCatalogView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation
//
//  EquipmentCatalogView.swift
//  SchoolShare2
//
//  Created on 26/03/2026.
//

import SwiftUI

struct EquipmentCatalogView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var searchText = ""
    @State private var selectedCategory: String = "All"
    @State private var showingAddEquipment = false
    @State private var layoutColumns: Int = 2
    @State private var userRole: UserRole = .teacher
    
    let categories = ["All", "STEM", "Athletics", "Facilities", "Arts", "Tech"]
    
    private func loadUserRole() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userRole = user.role
            }
        }
    }
    
    // Grid layout: 2 columns
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var filteredEquipment: [Equipment] {
        var filtered = firebaseService.equipment
        
        if selectedCategory != "All" {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.serialNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    searchBar
                        .padding(.top, Spacing.md)
                    
                    // Category Filters
                    categoryFilters
                    
                    // Equipment Grid
                    if firebaseService.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.brandPrimary)
                        Spacer()
                    } else if filteredEquipment.isEmpty {
                        Spacer()
                        emptyStateView
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(filteredEquipment) { equipment in
                                    EquipmentGridCard(equipment: equipment)
                                }
                            }
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.md)
                        }
                    }
                }
            }
            .navigationTitle("Equipment Catalog")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if userRole == .contactPerson || userRole == .admin {
                        Button(action: {
                            showingAddEquipment = true
                        }) {
                            Image(systemName: "plus")
                                .foregroundColor(.brandPrimary)
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .onAppear {
                loadUserRole()
                firebaseService.fetchEquipment()
            }
            .navigationDestination(isPresented: $showingAddEquipment) {
                AddEquipmentView()
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textTertiary)
                .font(.subheadline)
            
            TextField("Search equipment...", text: $searchText)
                .font(Typography.body)
                .foregroundColor(.textPrimary)
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textTertiary)
                }
            }
        }
        .padding(.vertical, Spacing.sm)
        .padding(.horizontal, Spacing.md)
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.sm)
    }
    
    // MARK: - Category Filters
    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                ForEach(categories, id: \.self) { category in
                    CategoryChip(
                        title: category,
                        isSelected: selectedCategory == category,
                        action: {
                            selectedCategory = category
                        }
                    )
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "cube.box")
                    .font(.system(size: 36))
                    .foregroundColor(.brandPrimary)
            }
            
            Text("No equipment found")
                .font(Typography.title3)
                .foregroundColor(.textPrimary)
            
            Text("Try adjusting your search or filters")
                .font(Typography.body)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Spacing.xl)
    }
}

// MARK: - Equipment Grid Card (Image-based)
struct EquipmentGridCard: View {
    let equipment: Equipment
    
    var body: some View {
        NavigationLink(destination: EquipmentDetailView(equipment: equipment)) {
            VStack(alignment: .leading, spacing: 8) {
                // Image or Icon
                ZStack {
                    if let imageUrl = equipment.imageUrl, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                                    .frame(width: 150, height: 120)
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 160, height: 120)
                                    .clipped()
                            case .failure:
                                Image(systemName: iconForCategory(equipment.category))
                                    .font(.system(size: 40))
                                    .foregroundColor(equipment.status.color)
                                    .frame(width: 160, height: 120)
                                    .background(Color.gray.opacity(0.1))
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(width: 160, height: 120)
                        .cornerRadius(12)
                    } else {
                        // No image - show icon
                        Image(systemName: iconForCategory(equipment.category))
                            .font(.system(size: 40))
                            .foregroundColor(equipment.status.color)
                            .frame(width: 160, height: 120)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                
                // Equipment Name
                Text(equipment.name)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                // Location
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                    Text(equipment.owningSchool)
                        .font(Typography.caption2)
                }
                .foregroundColor(.textTertiary)
                .lineLimit(1)
                
                // Status Badge
                StatusBadge(status: equipment.status)
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForCategory(_ category: String) -> String {
        switch category {
        case "STEM":
            return "cpu"
        case "Athletics":
            return "sportscourt"
        case "Facilities":
            return "hammer.fill"
        case "Arts":
            return "paintbrush.fill"
        case "Tech":
            return "desktopcomputer"
        default:
            return "cube.box.fill"
        }
    }
}

// MARK: - Category Chip (same as before)
struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.subheadline)
                .fontWeight(isSelected ? .semibold : .medium)
                .foregroundColor(isSelected ? .white : .textSecondary)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.xs)
                .background(isSelected ? Color.brandPrimary : Color.white)
                .cornerRadius(20)
        }
    }
}

// MARK: - Status Badge (same as before)
struct StatusBadge: View {
    let status: EquipmentStatus
    
    var body: some View {
        Text(status.displayText)
            .font(Typography.caption2)
            .fontWeight(.medium)
            .foregroundColor(status.color)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xxs)
            .background(status.color.opacity(0.12))
            .cornerRadius(12)
    }
}

#Preview {
    EquipmentCatalogView()
}
