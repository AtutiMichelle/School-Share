//
//  PendingRequestsView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 01/04/2026.
//

import Foundation
import SwiftUI
import FirebaseFirestore

struct PendingRequestsView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var pendingRequests: [BorrowRequest] = []
    @State private var isLoading = true
    @State private var selectedRequest: BorrowRequest?
    @State private var showApprovalView = false
    
    // Current user's school
    @State private var userSchool = ""
    @State private var userRole = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "clock.badge.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.brandPrimary)
                        
                        Text("Pending Approvals")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.textPrimary)
                        
                        Text("Requests waiting for your approval")
                            .font(Typography.subheadline)
                            .foregroundColor(.textSecondary)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                    
                    // Requests List
                    if isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.brandPrimary)
                        Spacer()
                    } else if pendingRequests.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.textTertiary)
                            
                            Text("No Pending Requests")
                                .font(Typography.title2)
                                .foregroundColor(.textPrimary)
                            
                            Text("All requests have been processed")
                                .font(Typography.body)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.horizontal, 40)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(pendingRequests) { request in
                                    PendingRequestCard(request: request, userSchool: userSchool)
                                        .onTapGesture {
                                            selectedRequest = request
                                            showApprovalView = true
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }
                }
            }
            .navigationTitle("Pending Approvals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        loadPendingRequests()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadUserInfo()
            }
            .navigationDestination(isPresented: $showApprovalView) {
                if let request = selectedRequest {
                    ApproveRequestView(request: request, onComplete: {
                        loadPendingRequests()
                    })
                }
            }
        }
    }
    
    private func loadUserInfo() {
        print("🟡 loadUserInfo called")
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                print("🟢 User loaded: \(user.name)")
                print("   School: \(user.school)")
                print("   Role: \(user.role)")
                userSchool = user.school
                userRole = user.role.rawValue
                loadPendingRequests()
            } else {
                print("🔴 No user found!")
                isLoading = false
            }
        }
    }
    
    private func loadPendingRequests() {
        print("🟡 loadPendingRequests called")
        print("   userSchool: \(userSchool)")
        isLoading = true
        
        // Fetch requests where borrower's school needs to approve (pending_borrower)
        print("🔍 Fetching pending_borrower requests...")
        firebaseService.db.collection("requests")
            .whereField("status", isEqualTo: "pending_borrower")
            .whereField("borrowerSchool", isEqualTo: userSchool)
            .getDocuments { snapshotA, errorA in
                if let error = errorA {
                    print("❌ Error fetching pending_borrower: \(error.localizedDescription)")
                }
                print("📊 pending_borrower count: \(snapshotA?.documents.count ?? 0)")
                
                // Fetch requests where equipment owner needs to approve (pending_owner)
                print("🔍 Fetching pending_owner requests...")
                self.firebaseService.db.collection("requests")
                    .whereField("status", isEqualTo: "pending_owner")
                    .whereField("equipmentOwner", isEqualTo: self.userSchool)
                    .getDocuments { snapshotB, errorB in
                        if let error = errorB {
                            print("❌ Error fetching pending_owner: \(error.localizedDescription)")
                        }
                        print("📊 pending_owner count: \(snapshotB?.documents.count ?? 0)")
                        
                        var requests: [BorrowRequest] = []
                        
                        // Add pending_borrower requests
                        for doc in snapshotA?.documents ?? [] {
                            print("📄 Doc (borrower): \(doc.documentID)")
                            if let request = self.createRequestFromDocument(doc) {
                                requests.append(request)
                                print("   ✅ Added: \(request.equipmentName)")
                            }
                        }
                        
                        // Add pending_owner requests
                        for doc in snapshotB?.documents ?? [] {
                            print("📄 Doc (owner): \(doc.documentID)")
                            if let request = self.createRequestFromDocument(doc) {
                                requests.append(request)
                                print("   ✅ Added: \(request.equipmentName)")
                            }
                        }
                        
                        print("📊 Total requests: \(requests.count)")
                        self.pendingRequests = requests.sorted { $0.requestDate > $1.requestDate }
                        self.isLoading = false
                        print("🟢 Loading complete")
                    }
            }
    }
    
    private func createRequestFromDocument(_ document: QueryDocumentSnapshot) -> BorrowRequest? {
        let data = document.data()
        
        guard let equipmentId = data["equipmentId"] as? String,
              let equipmentName = data["equipmentName"] as? String,
              let equipmentOwner = data["equipmentOwner"] as? String,
              let borrowerName = data["borrowerName"] as? String,
              let borrowerEmail = data["borrowerEmail"] as? String,
              let borrowerSchool = data["borrowerSchool"] as? String,
              let status = data["status"] as? String,
              let requestDate = (data["requestDate"] as? Timestamp)?.dateValue(),
              let expectedReturn = (data["expectedReturn"] as? Timestamp)?.dateValue()
        else {
            return nil
        }
        
        return BorrowRequest(
            id: document.documentID,
            equipmentId: equipmentId,
            equipmentName: equipmentName,
            equipmentOwner: equipmentOwner,
            borrowerName: borrowerName,
            borrowerEmail: borrowerEmail,
            borrowerSchool: borrowerSchool,
            requestDate: requestDate,
            expectedReturn: expectedReturn,
            status: RequestStatus(rawValue: status) ?? .pendingBorrower,
            notes: data["notes"] as? String
        )
    }
}

// MARK: - Pending Request Card
struct PendingRequestCard: View {
    let request: BorrowRequest
    let userSchool: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.brandPrimary.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "person.fill")
                        .font(.title3)
                        .foregroundColor(.brandPrimary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.borrowerName)
                        .font(Typography.subheadlineBold)
                        .foregroundColor(.textPrimary)
                    
                    Text(request.borrowerEmail)
                        .font(Typography.caption2)
                        .foregroundColor(.textTertiary)
                }
                
                Spacer()
                
                // Approval Badge
                Text(request.status == .pendingBorrower ? "Borrower School" : "Owner School")
                    .font(Typography.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(request.status == .pendingBorrower ? Color.orange : Color.purple)
                    .cornerRadius(12)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "cube.box.fill")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                    Text(request.equipmentName)
                        .font(Typography.subheadline)
                        .foregroundColor(.textPrimary)
                }
                
                HStack {
                    Image(systemName: "building.2.fill")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                    Text("Owner: \(request.equipmentOwner)")
                        .font(Typography.caption1)
                        .foregroundColor(.textSecondary)
                }
                
                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                    Text("Due: \(formattedDate(request.expectedReturn))")
                        .font(Typography.caption1)
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Approve Request View (Full Screen)
struct ApproveRequestView: View {
    let request: BorrowRequest
    let onComplete: () -> Void
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var isProcessing = false
    @State private var showSuccess = false
    @State private var declineReason = ""
    @State private var showDeclineSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                
                                Image(systemName: request.status == .pendingBorrower ? "building.2.fill" : "cube.box.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text("Approve Request")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text(request.status == .pendingBorrower ? "Borrower School Approval" : "Equipment Owner Approval")
                                .font(Typography.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 16)
                        
                        // Request Details Card
                        VStack(alignment: .leading, spacing: 16) {
                            DetailSection(title: "Equipment", value: request.equipmentName, icon: "cube.box.fill")
                            DetailSection(title: "Owner", value: request.equipmentOwner, icon: "building.2.fill")
                            DetailSection(title: "Borrower", value: request.borrowerName, icon: "person.fill")
                            DetailSection(title: "School", value: request.borrowerSchool, icon: "building.2.fill")
                            DetailSection(title: "Email", value: request.borrowerEmail, icon: "envelope.fill")
                            DetailSection(title: "Due Date", value: formattedDate(request.expectedReturn), icon: "calendar")
                            
                            if let notes = request.notes, !notes.isEmpty {
                                DetailSection(title: "Notes", value: notes, icon: "doc.text")
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button(action: approveRequest) {
                                HStack {
                                    if isProcessing {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "checkmark.circle.fill")
                                        Text("Approve Request")
                                            .font(Typography.headline)
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.green)
                                .cornerRadius(14)
                            }
                            .disabled(isProcessing)
                            
                            Button(action: {
                                showDeclineSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "xmark.circle.fill")
                                    Text("Decline Request")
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
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Request Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                    .foregroundColor(.brandPrimary)
                }
            }
            .alert("Success", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                    onComplete()
                }
            } message: {
                Text("Request has been approved successfully")
            }
            .alert("Decline Request", isPresented: $showDeclineSheet) {
                TextField("Reason for declining", text: $declineReason)
                Button("Cancel", role: .cancel) { }
                Button("Decline", role: .destructive) {
                    declineRequest()
                }
            } message: {
                Text("Please provide a reason for declining this request")
            }
        }
    }
    
    private func approveRequest() {
        isProcessing = true
        
        let newStatus: String
        if request.status == .pendingBorrower {
            newStatus = "pending_owner"
        } else {
            newStatus = "approved"
        }
        
        firebaseService.db.collection("requests")
            .document(request.id)
            .updateData(["status": newStatus]) { error in
                isProcessing = false
                
                if let error = error {
                    print("Error: \(error)")
                } else {
                    if newStatus == "approved" {
                        createLoanFromRequest()
                    } else {
                        showSuccess = true
                    }
                }
            }
    }
    
    private func createLoanFromRequest() {
        let loanId = "loan\(UUID().uuidString.prefix(8))"
        
        let loanData: [String: Any] = [
            "equipmentId": request.equipmentId,
            "equipmentName": request.equipmentName,
            "equipmentOwner": request.equipmentOwner, 
            "borrowingSchool": request.borrowerSchool,
            "borrowerName": request.borrowerName,
            "borrowerEmail": request.borrowerEmail,
            "checkoutDate": Timestamp(date: request.requestDate),
            "expectedReturn": Timestamp(date: request.expectedReturn),
            "actualReturn": NSNull(),
            "status": "active",
            "conditionAtCheckout": request.notes ?? "Good condition"
        ]
        
        firebaseService.db.collection("loans").document(loanId).setData(loanData) { error in
            if error == nil {
                firebaseService.db.collection("equipment")
                    .document(request.equipmentId)
                    .updateData(["status": "checkedOut"])
            }
            showSuccess = true
        }
    }
    
    private func declineRequest() {
        isProcessing = true
        
        firebaseService.db.collection("requests")
            .document(request.id)
            .updateData([
                "status": "declined",
                "declineReason": declineReason
            ]) { error in
                isProcessing = false
                if error == nil {
                    dismiss()
                    onComplete()
                }
            }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Detail Section
struct DetailSection: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.brandPrimary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typography.caption1)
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
    PendingRequestsView()
}
