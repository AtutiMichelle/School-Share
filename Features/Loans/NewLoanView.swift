//
//  NewLoanView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation
//
//  NewLoanView.swift
//  SchoolShare2
//
//  Created on 26/03/2026.
//

import SwiftUI
import FirebaseFirestore

struct NewLoanView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    
    // Loan Details
    @State private var selectedEquipment: Equipment?
    @State private var borrowerName = ""
    @State private var borrowerEmail = ""
    @State private var borrowingSchool = ""
    @State private var checkoutDate = Date()
    @State private var expectedReturn = Date().addingTimeInterval(7 * 24 * 60 * 60)
    @State private var conditionNotes = ""
    
    // UI States
    @State private var showEquipmentPicker = false
    @State private var schools: [School] = []
    @State private var isLoadingSchools = true
    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    // Current user
    @State private var currentUser: SchoolShareUser?
    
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
                                
                                Image(systemName: "arrow.right.arrow.left")
                                    .font(.system(size: 32))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text("New Loan")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text("Borrow equipment")
                                .font(Typography.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                        
                        // Form Card (includes submit button)
                        VStack(spacing: 20) {
                            // Equipment Selection
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Equipment *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                Button(action: {
                                    showEquipmentPicker = true
                                }) {
                                    HStack {
                                        Image(systemName: "cube.box.fill")
                                            .foregroundColor(.brandPrimary)
                                        
                                        Text(selectedEquipment?.name ?? "Select Equipment")
                                            .foregroundColor(selectedEquipment == nil ? .textTertiary : .textPrimary)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.textSecondary)
                                            .font(.caption)
                                    }
                                    .padding(.vertical, 14)
                                    .padding(.horizontal, 16)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                            }
                            
                            Divider()
                            
                            // Borrower Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Borrower Name *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.brandPrimary)
                                    
                                    TextField("", text: $borrowerName)
                                        .font(Typography.body)
                                        .placeholder(when: borrowerName.isEmpty) {
                                            Text("Enter borrower's full name")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            Divider()
                            
                            // Borrower Email
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Borrower Email *")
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
                                            Text("Enter borrower's email")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            Divider()
                            
                            // Borrowing School
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Borrowing School *")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                if isLoadingSchools {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                        Spacer()
                                    }
                                    .padding(.vertical, 14)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                } else {
                                    Menu {
                                        ForEach(schools) { school in
                                            Button(action: {
                                                borrowingSchool = school.name
                                            }) {
                                                HStack {
                                                    Text(school.name)
                                                    if borrowingSchool == school.name {
                                                        Image(systemName: "checkmark")
                                                            .foregroundColor(.brandPrimary)
                                                    }
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Image(systemName: "building.2.fill")
                                                .foregroundColor(.brandPrimary)
                                            
                                            Text(borrowingSchool.isEmpty ? "Select a school" : borrowingSchool)
                                                .foregroundColor(borrowingSchool.isEmpty ? .textTertiary : .textPrimary)
                                            
                                            Spacer()
                                            
                                            Image(systemName: "chevron.down")
                                                .foregroundColor(.textSecondary)
                                                .font(.caption)
                                        }
                                        .padding(.vertical, 14)
                                        .padding(.horizontal, 16)
                                        .background(Color.white)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                            
                            Divider()
                            
                            // Dates
                            // Dates Row (side by side)
                            HStack(spacing: 16) {
                                // Checkout Date
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Checkout Date")
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                    
                                    HStack {
                                        Image(systemName: "calendar")
                                            .foregroundColor(.brandPrimary)
                                        DatePicker("", selection: $checkoutDate, displayedComponents: .date)
                                            .datePickerStyle(.compact)
                                            .labelsHidden()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                                .frame(maxWidth: .infinity)
                                
                                // Expected Return Date
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Return Date *")
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                    
                                    HStack {
                                        Image(systemName: "calendar.badge.clock")
                                            .foregroundColor(.brandPrimary)
                                        DatePicker("", selection: $expectedReturn, displayedComponents: .date)
                                            .datePickerStyle(.compact)
                                            .labelsHidden()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, 4)
                            
                            Divider()
                            
                            // Condition Notes
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Condition Notes")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack(alignment: .top) {
                                    Image(systemName: "doc.text.fill")
                                        .foregroundColor(.brandPrimary)
                                        .padding(.top, 12)
                                    
                                    TextField("", text: $conditionNotes, axis: .vertical)
                                        .font(Typography.body)
                                        .placeholder(when: conditionNotes.isEmpty) {
                                            Text("Any notes about equipment condition")
                                                .foregroundColor(.textTertiary)
                                        }
                                        .lineLimit(3...6)
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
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
                            
                            // Create Loan Button (inside the card)
                            Button(action: createLoan) {
                                HStack {
                                    if isSaving {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "checkmark.circle.fill")
                                        Text("Create Loan")
                                            .font(Typography.headline)
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(isFormValid ? Color.brandPrimary : Color.gray)
                                .cornerRadius(14)
                            }
                            .disabled(!isFormValid || isSaving)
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
            .navigationTitle("New Loan")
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
                loadData()
            }
            .navigationDestination(isPresented: $showEquipmentPicker) {
                EquipmentPickerView(selectedEquipment: $selectedEquipment)
            }
        }
    }
    
    private var isFormValid: Bool {
        selectedEquipment != nil &&
        !borrowerName.isEmpty &&
        !borrowerEmail.isEmpty &&
        !borrowingSchool.isEmpty &&
        expectedReturn > checkoutDate
    }
    
    private func loadData() {
        // Load schools
        isLoadingSchools = true
        firebaseService.db.collection("schools").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                if let documents = snapshot?.documents {
                    schools = documents.compactMap { document in
                        let data = document.data()
                        return School(
                            id: document.documentID,
                            name: data["name"] as? String ?? "",
                            address: data["address"] as? String,
                            contactPerson: data["contactPerson"] as? String,
                            contactEmail: data["contactEmail"] as? String,
                            contactPhone: data["contactPhone"] as? String
                        )
                    }
                }
                isLoadingSchools = false
            }
        }
        
        // Load current user
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                borrowerName = user.name
                borrowerEmail = user.email
                borrowingSchool = user.school
            }
        }
    }
    
    private func createLoan() {
        guard let equipment = selectedEquipment else { return }
        
        isSaving = true
        showError = false
        
        let loanId = "loan\(UUID().uuidString.prefix(8))"
        
        let loanData: [String: Any] = [
            "equipmentId": equipment.id,
            "equipmentName": equipment.name,
            "borrowingSchool": borrowingSchool,
            "borrowerName": borrowerName,
            "borrowerEmail": borrowerEmail,
            "checkoutDate": Timestamp(date: checkoutDate),
            "expectedReturn": Timestamp(date: expectedReturn),
            "actualReturn": NSNull(),
            "status": "active",
            "conditionAtCheckout": conditionNotes.isEmpty ? "Good condition" : conditionNotes
        ]
        
        firebaseService.db.collection("loans").document(loanId).setData(loanData) { error in
            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
                isSaving = false
            } else {
                firebaseService.db.collection("equipment")
                    .document(equipment.id)
                    .updateData(["status": "checkedOut"]) { _ in
                        firebaseService.fetchEquipment()
                        firebaseService.fetchLoans()
                        isSaving = false
                        dismiss()
                    }
            }
        }
    }
}

// MARK: - Equipment Picker View
struct EquipmentPickerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    @Binding var selectedEquipment: Equipment?
    @State private var searchText = ""
    
    var availableEquipment: [Equipment] {
        firebaseService.equipment.filter { $0.status == .available }
    }
    
    var filteredEquipment: [Equipment] {
        if searchText.isEmpty {
            return availableEquipment
        } else {
            return availableEquipment.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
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
                        
                        TextField("Search equipment...", text: $searchText)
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
                    
                    // Equipment List
                    if firebaseService.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.brandPrimary)
                        Spacer()
                    } else if filteredEquipment.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "cube.box")
                                .font(.system(size: 60))
                                .foregroundColor(.textTertiary)
                            Text("No available equipment")
                                .font(Typography.title3)
                                .foregroundColor(.textPrimary)
                            Text("All equipment is currently checked out")
                                .font(Typography.body)
                                .foregroundColor(.textSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredEquipment) { equipment in
                                    EquipmentPickerRow(equipment: equipment)
                                        .onTapGesture {
                                            selectedEquipment = equipment
                                            dismiss()
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }
                }
            }
            .navigationTitle("Select Equipment")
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
                firebaseService.fetchEquipment()
            }
        }
    }
}

// MARK: - Equipment Picker Row
struct EquipmentPickerRow: View {
    let equipment: Equipment
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.brandPrimary.opacity(0.1))
                    .frame(width: 48, height: 48)
                
                Image(systemName: "cube.box.fill")
                    .font(.title3)
                    .foregroundColor(.brandPrimary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(equipment.name)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                Text(equipment.description)
                    .font(Typography.caption1)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
                
                Text(equipment.owningSchool)
                    .font(Typography.caption2)
                    .foregroundColor(.textTertiary)
            }
            
            Spacer()
            
            StatusBadge(status: equipment.status)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    NewLoanView()
}
