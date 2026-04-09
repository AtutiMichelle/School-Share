//
//  RequestEquipmentView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 27/03/2026.
//
import Foundation
import SwiftUI
import FirebaseFirestore

struct RequestEquipmentView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    let equipment: Equipment
    
    // Form Fields
    @State private var borrowerName = ""
    @State private var borrowerEmail = ""
    @State private var borrowerSchool = ""
    @State private var expectedReturn = Date().addingTimeInterval(7 * 24 * 60 * 60)
    @State private var notes = ""
    
    // UI States
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    // Computed property to check if current user is a contact person at their school
    private var isContactPersonAtSchool: Bool {
        guard let user = firebaseService.currentUser else { return false }
        return user.role == .contactPerson && user.school == borrowerSchool
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text("Request to Borrow")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text(equipment.name)
                                .font(Typography.subheadline)
                                .foregroundColor(.brandPrimary)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                        
                        // Form Card
                        VStack(spacing: 20) {
                            // Equipment Info
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Equipment Details")
                                    .font(Typography.headline)
                                    .foregroundColor(.textPrimary)
                                
                                HStack {
                                    Image(systemName: "cube.box.fill")
                                        .foregroundColor(.brandPrimary)
                                    Text(equipment.name)
                                        .font(Typography.body)
                                    Spacer()
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(Color.brandPrimaryLight)
                                .cornerRadius(10)
                                
                                HStack {
                                    Image(systemName: "building.2.fill")
                                        .foregroundColor(.brandPrimary)
                                    Text("Owner: \(equipment.owningSchool)")
                                        .font(Typography.caption1)
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                                .padding(.horizontal, 12)
                            }
                            
                            Divider()
                            
                            // Borrower Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Your Name *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.brandPrimary)
                                    TextField("", text: $borrowerName)
                                        .font(Typography.body)
                                        .placeholder(when: borrowerName.isEmpty) {
                                            Text("Enter your full name")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Borrower Email
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Your Email *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(.brandPrimary)
                                    TextField("", text: $borrowerEmail)
                                        .font(Typography.body)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .placeholder(when: borrowerEmail.isEmpty) {
                                            Text("Enter your email")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Borrower School
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Your School *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "building.2.fill")
                                        .foregroundColor(.brandPrimary)
                                    TextField("", text: $borrowerSchool)
                                        .font(Typography.body)
                                        .placeholder(when: borrowerSchool.isEmpty) {
                                            Text("Enter your school name")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Expected Return Date
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Expected Return Date *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(.brandPrimary)
                                    DatePicker("", selection: $expectedReturn, displayedComponents: .date)
                                        .datePickerStyle(.compact)
                                        .labelsHidden()
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Notes
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes (Optional)")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack(alignment: .top) {
                                    Image(systemName: "doc.text")
                                        .foregroundColor(.brandPrimary)
                                        .padding(.top, 12)
                                    TextField("", text: $notes, axis: .vertical)
                                        .font(Typography.body)
                                        .placeholder(when: notes.isEmpty) {
                                            Text("Any additional information?")
                                                .foregroundColor(.textTertiary)
                                        }
                                        .lineLimit(3...6)
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Info Banner for Contact Person
                            if isContactPersonAtSchool {
                                HStack(spacing: 12) {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundColor(.brandPrimary)
                                    Text("As a contact person, this request will go directly to the equipment owner's school for approval.")
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                }
                                .padding(12)
                                .background(Color.brandPrimaryLight)
                                .cornerRadius(10)
                            }
                            
                            // Error Message
                            if showError {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.error)
                                    Text(errorMessage)
                                        .font(Typography.caption1)
                                        .foregroundColor(.error)
                                }
                                .padding(.vertical, 8)
                            }
                            
                            // Submit Button
                            Button(action: submitRequest) {
                                HStack {
                                    if isSubmitting {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "paperplane.fill")
                                        Text("Submit Request")
                                            .font(Typography.headline)
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(isFormValid ? Color.brandPrimary : Color.gray)
                                .cornerRadius(14)
                            }
                            .disabled(!isFormValid || isSubmitting)
                            .padding(.top, 8)
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(28)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Borrow Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                    .foregroundColor(.brandPrimary)
                }
            }
            .onAppear {
                loadCurrentUser()
            }
            .alert("Request Submitted", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                if isContactPersonAtSchool {
                    Text("Your request has been sent directly to the equipment owner's school for approval.")
                } else {
                    Text("Your request has been sent to your school's contact person for approval.")
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !borrowerName.isEmpty &&
        !borrowerEmail.isEmpty &&
        !borrowerSchool.isEmpty &&
        expectedReturn > Date()
    }
    
    private func loadCurrentUser() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                borrowerName = user.name
                borrowerEmail = user.email
                borrowerSchool = user.school
            }
        }
    }
    
    private func submitRequest() {
        isSubmitting = true
        showError = false
        
        let requestId = "req\(UUID().uuidString.prefix(8))"
        
        // Determine initial status based on who is requesting
        var initialStatus = "pending_borrower"
        
        // If current user is a contact person at the borrower's school, skip School A approval
        if let currentUser = firebaseService.currentUser,
           currentUser.role == .contactPerson,
           currentUser.school == borrowerSchool {
            initialStatus = "pending_owner"
            print("🟡 Contact person requesting - skipping School A approval")
        }
        
        let requestData: [String: Any] = [
            "equipmentId": equipment.id,
            "equipmentName": equipment.name,
            "equipmentOwner": equipment.owningSchool,
            "borrowerName": borrowerName,
            "borrowerEmail": borrowerEmail,
            "borrowerSchool": borrowerSchool,
            "requestDate": Timestamp(date: Date()),
            "expectedReturn": Timestamp(date: expectedReturn),
            "status": initialStatus,
            "notes": notes
        ]
        
        print("📤 Submitting request with status: \(initialStatus)")
        
        firebaseService.db.collection("requests").document(requestId).setData(requestData) { error in
            isSubmitting = false
            
            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
                print("❌ Error: \(error)")
            } else {
                showSuccess = true
                print("✅ Request created with status: \(initialStatus)")
            }
        }
    }
}

// MARK: - Placeholder Extension

#Preview {
    RequestEquipmentView(equipment: Equipment.sampleEquipment[0])
}
