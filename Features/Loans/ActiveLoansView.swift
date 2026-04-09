//
//  ActiveLoansView.swift
//  SchoolShare2
//
//  Created on 01/04/2026.
//
import Foundation
import SwiftUI
import FirebaseFirestore

struct ActiveLoansView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var userSchool = ""
    @State private var userRole: UserRole = .teacher
    @State private var pendingCount = 0
    @State private var isLoadingCount = true
    @State private var recentLoans: [Loan] = []
    @State private var isLoadingLoans = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Section (Centered, Smaller)
                        headerSection
                        
                        // Two Cards Side by Side (only for contact persons and admins)
                        if userRole == .contactPerson || userRole == .admin {
                            cardsRow
                        }
                        
                        // Recent Active Loans Section
                        recentLoansSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        loadData()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadData()
            }
        }
    }
    
    // MARK: - Header Section (Centered, Smaller)
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Loans & Approvals")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text(roleDescription)
                .font(Typography.body)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
    
    private var roleDescription: String {
        switch userRole {
        case .teacher:
            return "Track your borrowed equipment"
        case .contactPerson:
            return "Manage school loans and approvals"
        case .admin:
            return "Overview of all loans"
        default:
            return "Manage your loans"
        }
    }
    
    // MARK: - Two Cards Side by Side
    private var cardsRow: some View {
        HStack(spacing: 16) {
            // Pending Approvals Card
            NavigationLink(destination: PendingRequestsView()) {
                VStack(alignment: .leading, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.orange, Color.orange.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "clock.badge.exclamationmark")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    
                    Text("Pending Approvals")
                        .font(Typography.subheadlineBold)
                        .foregroundColor(.textPrimary)
                    
                    if isLoadingCount {
                        Text("Loading...")
                            .font(Typography.caption1)
                            .foregroundColor(.textSecondary)
                    } else if pendingCount > 0 {
                        Text("\(pendingCount) request\(pendingCount == 1 ? "" : "s")")
                            .font(Typography.caption1)
                            .foregroundColor(.orange)
                    } else {
                        Text("No pending")
                            .font(Typography.caption1)
                            .foregroundColor(.textSecondary)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Loan History Card
            NavigationLink(destination: LoanHistoryView()) {
                VStack(alignment: .leading, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.brandPrimary, Color.brandPrimary.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    
                    Text("Loan History")
                        .font(Typography.subheadlineBold)
                        .foregroundColor(.textPrimary)
                    
                    Text("View all loans")
                        .font(Typography.caption1)
                        .foregroundColor(.textSecondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Recent Active Loans Section
    private var recentLoansSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Active Loans")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                NavigationLink(destination: LoanHistoryView()) {
                    Text("View All")
                        .font(Typography.caption1)
                        .foregroundColor(.brandPrimary)
                }
            }
            
            if isLoadingLoans {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(.brandPrimary)
                    Spacer()
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
            } else if recentLoans.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .font(.title)
                            .foregroundColor(.textTertiary)
                        Text("No active loans")
                            .font(Typography.body)
                            .foregroundColor(.textSecondary)
                    }
                    Spacer()
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
            } else {
                VStack(spacing: 12) {
                    ForEach(recentLoans) { loan in
                        NavigationLink(destination: ReturnLoanView(loan: loan)) {
                            RecentLoanCard(loan: loan)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }
    
    private func loadData() {
        loadUserInfo()
        firebaseService.fetchLoans()
    }
    
    private func loadUserInfo() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userSchool = user.school
                userRole = user.role
                loadPendingCount()
                loadRecentLoans()
            }
        }
    }
    
    private func loadPendingCount() {
        isLoadingCount = true
        var count = 0
        let group = DispatchGroup()
        
        if userRole == .contactPerson || userRole == .admin {
            group.enter()
            firebaseService.db.collection("requests")
                .whereField("status", isEqualTo: "pending_borrower")
                .whereField("borrowerSchool", isEqualTo: userSchool)
                .getDocuments { snapshot, _ in
                    count += snapshot?.documents.count ?? 0
                    group.leave()
                }
            
            group.enter()
            firebaseService.db.collection("requests")
                .whereField("status", isEqualTo: "pending_owner")
                .whereField("equipmentOwner", isEqualTo: userSchool)
                .getDocuments { snapshot, _ in
                    count += snapshot?.documents.count ?? 0
                    group.leave()
                }
        }
        
        group.notify(queue: .main) {
            pendingCount = count
            isLoadingCount = false
        }
    }
    
    private func loadRecentLoans() {
        isLoadingLoans = true
        
        firebaseService.db.collection("loans")
            .getDocuments { snapshot, error in
                var allLoans: [Loan] = []
                
                for document in snapshot?.documents ?? [] {
                    let data = document.data()
                    
                    let checkoutDate = (data["checkoutDate"] as? Timestamp)?.dateValue() ?? Date()
                    let expectedReturn = (data["expectedReturn"] as? Timestamp)?.dateValue() ?? Date()
                    let actualReturn = (data["actualReturn"] as? Timestamp)?.dateValue()
                    
                    let loan = Loan(
                        id: document.documentID,
                        equipmentId: data["equipmentId"] as? String ?? "",
                        equipmentName: data["equipmentName"] as? String ?? "",
                        equipmentOwner: data["equipmentOwner"] as? String ?? "",
                        borrowingSchool: data["borrowingSchool"] as? String ?? "",
                        borrowerName: data["borrowerName"] as? String ?? "",
                        borrowerEmail: data["borrowerEmail"] as? String ?? "",
                        checkoutDate: checkoutDate,
                        expectedReturn: expectedReturn,
                        actualReturn: actualReturn,
                        status: LoanStatus(rawValue: data["status"] as? String ?? "active") ?? .active,
                        conditionAtCheckout: data["conditionAtCheckout"] as? String
                    )
                    allLoans.append(loan)
                }
                
                // Role-based filtering for active loans
                var activeLoans: [Loan]
                switch userRole {
                case .teacher:
                    guard let userEmail = firebaseService.currentUser?.email else {
                        recentLoans = []
                        isLoadingLoans = false
                        return
                    }
                    activeLoans = allLoans.filter {
                        $0.borrowerEmail == userEmail &&
                        ($0.status == .active || $0.status == .overdue)
                    }
                case .contactPerson:
                    activeLoans = allLoans.filter {
                        ($0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool) &&
                        ($0.status == .active || $0.status == .overdue)
                    }
                case .admin:
                    activeLoans = allLoans.filter { $0.status == .active || $0.status == .overdue }
                default:
                    activeLoans = []
                }
                
                // Sort by most recent and take first 4
                recentLoans = activeLoans.sorted { $0.checkoutDate > $1.checkoutDate }.prefix(4).map { $0 }
                isLoadingLoans = false
            }
    }
}

// MARK: - Recent Loan Card
struct RecentLoanCard: View {
    let loan: Loan
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(loanColor.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "cube.box.fill")
                    .font(.title3)
                    .foregroundColor(loanColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(loan.equipmentName)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                Text("Due: \(formattedDate(loan.expectedReturn))")
                    .font(Typography.caption2)
                    .foregroundColor(.textTertiary)
            }
            
            Spacer()
            
            Text(statusText)
                .font(Typography.caption2)
                .fontWeight(.medium)
                .foregroundColor(loanColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(loanColor.opacity(0.1))
                .cornerRadius(12)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
    
    private var loanColor: Color {
        if loan.status == .overdue {
            return .error
        }
        if Calendar.current.isDateInToday(loan.expectedReturn) {
            return .warning
        }
        return .brandPrimary
    }
    
    private var statusText: String {
        if loan.status == .overdue {
            return "Overdue"
        }
        if Calendar.current.isDateInToday(loan.expectedReturn) {
            return "Due Today"
        }
        return "Active"
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Return Loan View
struct ReturnLoanView: View {
    let loan: Loan
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var conditionNotes = ""
    @State private var isReturning = false
    @State private var showSuccess = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Icon
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 80, height: 80)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "arrow.left.arrow.right")
                                    .font(.system(size: 40))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text("Return Equipment")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                        }
                        .padding(.top, 20)
                        
                        // Equipment Info Card
                        VStack(spacing: 12) {
                            Text(loan.equipmentName)
                                .font(Typography.title2)
                                .foregroundColor(.textPrimary)
                            
                            HStack {
                                Text("Borrowed by:")
                                    .font(Typography.caption1)
                                Text(loan.borrowerName)
                                    .font(Typography.subheadlineBold)
                            }
                            .foregroundColor(.textSecondary)
                            
                            HStack {
                                Text("Due Date:")
                                    .font(Typography.caption1)
                                Text(formattedDate(loan.expectedReturn))
                                    .font(Typography.subheadlineBold)
                            }
                            .foregroundColor(.textSecondary)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 20)
                        
                        // Condition Notes
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Condition Notes")
                                .font(Typography.caption1)
                                .foregroundColor(.textSecondary)
                            
                            TextField("Any damage or issues?", text: $conditionNotes, axis: .vertical)
                                .font(Typography.body)
                                .padding(12)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 20)
                        
                        // Return Button
                        Button(action: returnEquipment) {
                            HStack {
                                if isReturning {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Confirm Return")
                                        .font(Typography.headline)
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.brandPrimary)
                            .cornerRadius(14)
                        }
                        .disabled(isReturning)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Return Loan")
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
                }
            } message: {
                Text("Equipment has been returned successfully")
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func returnEquipment() {
        isReturning = true
        
        firebaseService.db.collection("loans")
            .document(loan.id)
            .updateData([
                "status": "returned",
                "actualReturn": Timestamp(date: Date()),
                "returnCondition": conditionNotes
            ]) { error in
                if let error = error {
                    print("Error returning equipment: \(error)")
                    isReturning = false
                } else {
                    firebaseService.db.collection("equipment")
                        .document(loan.equipmentId)
                        .updateData(["status": "available"]) { _ in
                            firebaseService.fetchLoans()
                            firebaseService.fetchEquipment()
                            isReturning = false
                            showSuccess = true
                        }
                }
            }
    }
}

#Preview {
    ActiveLoansView()
}
