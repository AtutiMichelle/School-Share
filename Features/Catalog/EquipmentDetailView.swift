//
//  EquipmentDetailView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation
import SwiftUI

struct EquipmentDetailView: View {
    let equipment: Equipment
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var showReportAlert = false
    @State private var userSchool = ""
    @State private var userRole: UserRole = .teacher
    
    // Computed property to determine if equipment belongs to user's school
    private var isOwnSchoolEquipment: Bool {
        return userSchool == equipment.owningSchool
    }
    
    var body: some View {
        ZStack {
            Color.brandPrimaryLight
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Equipment Header with Image
                    VStack(spacing: 16) {
                        // Image or Icon
                        if let imageUrl = equipment.imageUrl, let url = URL(string: imageUrl) {
                            // Display image from URL
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(width: 120, height: 120)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                case .failure:
                                    // Fallback to icon if image fails to load
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 100, height: 100)
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                        .overlay(
                                            Image(systemName: iconForCategory(equipment.category))
                                                .font(.system(size: 48))
                                                .foregroundColor(equipment.status.color)
                                        )
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            .frame(width: 120, height: 120)
                        } else {
                            // No image - show icon
                            Circle()
                                .fill(Color.white)
                                .frame(width: 100, height: 100)
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                .overlay(
                                    Image(systemName: iconForCategory(equipment.category))
                                        .font(.system(size: 48))
                                        .foregroundColor(equipment.status.color)
                                )
                        }
                        
                        // Name and Description
                        VStack(spacing: 8) {
                            Text(equipment.name)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .multilineTextAlignment(.center)
                            
                            Text(equipment.description)
                                .font(Typography.body)
                                .foregroundColor(.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        // Status Badge
                        StatusBadgeLarge(status: equipment.status)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 24)
                    .padding(.horizontal, 20)
                    .background(Color.white)
                    .cornerRadius(28)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    
                    // Details Card
                    VStack(spacing: 20) {
                        DetailRow(
                            icon: "barcode",
                            title: "Serial Number",
                            value: equipment.serialNumber
                        )
                        
                        Divider()
                        
                        DetailRow(
                            icon: "location.fill",
                            title: "Location",
                            value: equipment.owningSchool
                        )
                        
                        Divider()
                        
                        DetailRow(
                            icon: "tag.fill",
                            title: "Category",
                            value: equipment.category
                        )
                        
                        Divider()
                        
                        DetailRow(
                            icon: "clock.fill",
                            title: "Status",
                            value: equipment.status.displayText,
                            valueColor: equipment.status.color
                        )
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        // Request Equipment Button - Only show if equipment is from a different school
                        if !isOwnSchoolEquipment {
                            if equipment.status == .available {
                                NavigationLink(destination: RequestEquipmentView(equipment: equipment)) {
                                    HStack {
                                        Image(systemName: "paperplane.fill")
                                        Text("Request Equipment")
                                            .font(Typography.headline)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.brandPrimary)
                                    .cornerRadius(14)
                                }
                            } else {
                                // Equipment not available
                                HStack {
                                    Image(systemName: "clock.fill")
                                    Text("Not Available")
                                        .font(Typography.headline)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.gray)
                                .cornerRadius(14)
                            }
                        } else {
                            // Own school equipment - show info message
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Your School's Equipment")
                                    .font(Typography.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.gray)
                            .cornerRadius(14)
                        }
                        
                        // Report Issue Button (always shown)
                        Button(action: {
                            showReportAlert = true
                        }) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle")
                                Text("Report Issue")
                                    .font(Typography.subheadline)
                            }
                            .foregroundColor(.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.error.opacity(0.3), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationTitle("Equipment Details")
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
            loadUserInfo()
        }
        .alert("Report Issue", isPresented: $showReportAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Submit") {
                // Report issue action
            }
        } message: {
            Text("Report a problem with \(equipment.name)?")
        }
    }
    
    private func loadUserInfo() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userSchool = user.school
                userRole = user.role
                print("🟢 User loaded: \(user.name)")
                print("   School: \(userSchool)")
                print("   Role: \(userRole)")
                print("   Equipment Owner: \(equipment.owningSchool)")
                print("   Is own school: \(isOwnSchoolEquipment)")
            }
        }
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

// MARK: - Detail Row Component
struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    var valueColor: Color = .textPrimary
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.brandPrimary)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typography.caption1)
                    .foregroundColor(.textTertiary)
                
                Text(value)
                    .font(Typography.body)
                    .foregroundColor(valueColor)
                    .fontWeight(valueColor == .textPrimary ? .regular : .medium)
            }
            
            Spacer()
        }
    }
}

// MARK: - Large Status Badge
struct StatusBadgeLarge: View {
    let status: EquipmentStatus
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(status.color)
                .frame(width: 10, height: 10)
            
            Text(status.displayText)
                .font(Typography.subheadline)
                .fontWeight(.medium)
                .foregroundColor(status.color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(status.color.opacity(0.1))
        .cornerRadius(20)
    }
}

#Preview {
    EquipmentDetailView(equipment: Equipment.sampleEquipment[0])
}
