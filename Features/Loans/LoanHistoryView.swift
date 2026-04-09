//
//  LoanHistoryView.swift
//  SchoolShare2
//
//  Created on 09/04/2026.
//
import Foundation
import SwiftUI
import FirebaseFirestore

struct LoanHistoryView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var allLoans: [Loan] = []
    @State private var isLoading = true
    @State private var selectedFilter: LoanHistoryFilter = .all
    @State private var userRole: UserRole = .teacher
    @State private var userSchool = ""
    @State private var userEmail = ""
    
    enum LoanHistoryFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case returned = "Returned"
        case overdue = "Overdue"
    }
    
    var filteredLoans: [Loan] {
        switch selectedFilter {
        case .all:
            return allLoans
        case .active:
            return allLoans.filter { $0.status == .active }
        case .returned:
            return allLoans.filter { $0.status == .returned }
        case .overdue:
            return allLoans.filter { $0.status == .overdue }
        }
    }
    
    // MARK: - Filter Picker Component
    private var filterPicker: some View {
        HStack(spacing: 0) {
            ForEach(LoanHistoryFilter.allCases, id: \.self) { filter in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = filter
                    }
                }) {
                    Text(filter.rawValue)
                        .font(Typography.subheadline)
                        .fontWeight(selectedFilter == filter ? .semibold : .regular)
                        .foregroundColor(selectedFilter == filter ? .white : .textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedFilter == filter ? Color.brandPrimary : Color.clear
                        )
                        .cornerRadius(8)
                }
            }
        }
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Filter Picker
                    filterPicker
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)
                    
                    // Content
                    if isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.brandPrimary)
                        Spacer()
                    } else if filteredLoans.isEmpty {
                        emptyStateView
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredLoans) { loan in
                                    LoanHistoryCard(loan: loan)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }
                }
            }
            .navigationTitle("Loan History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
               
                
                // Refresh button
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        loadAllLoans()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadUserInfo()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 36))
                    .foregroundColor(.brandPrimary)
            }
            
            Text("No Loans Found")
                .font(Typography.title2)
                .foregroundColor(.textPrimary)
            
            Text(emptyStateMessage)
                .font(Typography.body)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
    
    private var emptyStateMessage: String {
        switch selectedFilter {
        case .all:
            return "No loans found"
        case .active:
            return "No active loans"
        case .returned:
            return "No returned loans"
        case .overdue:
            return "No overdue loans"
        }
    }
    
    private func loadUserInfo() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userRole = user.role
                userSchool = user.school
                userEmail = user.email
                loadAllLoans()
            }
        }
    }
    
    private func loadAllLoans() {
        isLoading = true
        
        firebaseService.db.collection("loans")
            .getDocuments { snapshot, error in
                var loans: [Loan] = []
                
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
                    loans.append(loan)
                }
                
                // Role-based filtering
                switch userRole {
                case .teacher:
                    allLoans = loans.filter { $0.borrowerEmail == userEmail }
                case .contactPerson:
                    allLoans = loans.filter {
                        $0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool
                    }
                case .admin:
                    allLoans = loans
                default:
                    allLoans = []
                }
                
                // Sort by most recent checkout date
                allLoans.sort { $0.checkoutDate > $1.checkoutDate }
                
                isLoading = false
            }
    }
}

// MARK: - Loan History Card
struct LoanHistoryCard: View {
    let loan: Loan
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundColor(statusColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(loan.equipmentName)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                Text(loan.borrowerName)
                    .font(Typography.caption1)
                    .foregroundColor(.textSecondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    Text(dateText)
                        .font(Typography.caption2)
                }
                .foregroundColor(.textTertiary)
            }
            
            Spacer()
            
            Text(statusText)
                .font(Typography.caption2)
                .fontWeight(.medium)
                .foregroundColor(statusColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.1))
                .cornerRadius(12)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
    
    private var statusColor: Color {
        switch loan.status {
        case .active:
            return .brandPrimary
        case .returned:
            return .green
        case .overdue:
            return .error
        }
    }
    
    private var statusText: String {
        switch loan.status {
        case .active:
            return "Active"
        case .returned:
            return "Returned"
        case .overdue:
            return "Overdue"
        }
    }
    
    private var iconName: String {
        switch loan.status {
        case .active:
            return "cube.box.fill"
        case .returned:
            return "checkmark.circle.fill"
        case .overdue:
            return "exclamationmark.triangle.fill"
        }
    }
    
    private var dateText: String {
        if loan.status == .returned, let date = loan.actualReturn {
            return "Returned \(formattedDate(date))"
        } else {
            return "Due \(formattedDate(loan.expectedReturn))"
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

#Preview {
    LoanHistoryView()
}
