//
//  ProfileView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//


import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ProfileView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var user: SchoolShareUser?
    @State private var userStats = UserStats(activeLoans: 0, totalLoans: 0, onTimeRate: 0)
    @State private var showLogoutAlert = false
    @State private var darkMode = false
    @State private var notifications = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Profile Header
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 100, height: 100)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                
                                Text(user?.name.prefix(1).uppercased() ?? "U")
                                    .font(.system(size: 48, weight: .medium))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text(user?.name ?? "User")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text(user?.email ?? "")
                                .font(Typography.body)
                                .foregroundColor(.textSecondary)
                            
                            // Role Badge - Different color for Admin
                            if user?.role == .admin {
                                Text("District Administrator")
                                    .font(Typography.caption1)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(Color.purple)
                                    .cornerRadius(12)
                            } else {
                                Text(user?.role.displayText ?? "Teacher")
                                    .font(Typography.caption1)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(Color.brandPrimary)
                                    .cornerRadius(12)
                            }
                            
                            // School (only for non-admin users)
                            if user?.role != .admin, let school = user?.school, !school.isEmpty {
                                HStack(spacing: 8) {
                                    Image(systemName: "building.2.fill")
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)
                                    Text(school)
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                }
                                .padding(.top, 4)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Stats Cards
                        HStack(spacing: 12) {
                            StatCard(
                                value: "\(userStats.activeLoans)",
                                label: "Active Loans",
                                icon: "clock.fill",
                                gradientStart: Color.brandPrimary,
                                gradientEnd: Color.brandPrimary.opacity(0.7)
                            )
                            
                            StatCard(
                                value: "\(userStats.totalLoans)",
                                label: "Total Loans",
                                icon: "arrow.left.arrow.right",
                                gradientStart: Color.brandPrimary,
                                gradientEnd: Color.brandPrimary.opacity(0.7)
                            )
                            
                            StatCard(
                                value: "\(userStats.onTimeRate)%",
                                label: "On Time Rate",
                                icon: "checkmark.circle.fill",
                                gradientStart: Color.green,
                                gradientEnd: Color.green.opacity(0.7)
                            )
                        }
                        .padding(.horizontal, 16)
                        
                        // My Active Loans Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("My Active Loans")
                                    .font(Typography.headline)
                                    .foregroundColor(.textPrimary)
                                
                                Spacer()
                                
                                NavigationLink(destination: ActiveLoansView()) {
                                    Text("View All")
                                        .font(Typography.caption1)
                                        .foregroundColor(.brandPrimary)
                                }
                            }
                            
                            if firebaseService.isLoading {
                                HStack {
                                    Spacer()
                                    ProgressView()
                                    Spacer()
                                }
                                .padding()
                            } else if userActiveLoans.isEmpty {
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
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(userActiveLoans.prefix(3)) { loan in
                                        MyLoanRow(loan: loan)
                                        if loan.id != userActiveLoans.prefix(3).last?.id {
                                            Divider()
                                        }
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        
                        // Preferences Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Preferences")
                                .font(Typography.headline)
                                .foregroundColor(.textPrimary)
                            
                            Toggle(isOn: $notifications) {
                                HStack {
                                    Image(systemName: "bell.fill")
                                        .frame(width: 24)
                                        .foregroundColor(.brandPrimary)
                                    Text("Notifications")
                                        .font(Typography.body)
                                }
                            }
                            .tint(.brandPrimary)
                            
                            Toggle(isOn: $darkMode) {
                                HStack {
                                    Image(systemName: "moon.fill")
                                        .frame(width: 24)
                                        .foregroundColor(.brandPrimary)
                                    Text("Dark Mode")
                                        .font(Typography.body)
                                }
                            }
                            .tint(.brandPrimary)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        
                        // Management Section (for contact persons and admins)
                        if user?.role == .contactPerson || user?.role == .admin {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Management")
                                    .font(Typography.headline)
                                    .foregroundColor(.textPrimary)
                                
                                NavigationLink(destination: PendingRequestsView()) {
                                    HStack {
                                        Image(systemName: "clock.badge.exclamationmark")
                                            .foregroundColor(.brandPrimary)
                                            .frame(width: 30)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Pending Approvals")
                                                .font(Typography.body)
                                                .foregroundColor(.textPrimary)
                                            
                                            Text("Requests waiting for approval")
                                                .font(Typography.caption2)
                                                .foregroundColor(.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.textTertiary)
                                    }
                                    .padding(16)
                                    .background(Color.white)
                                    .cornerRadius(16)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                NavigationLink(destination: LoanHistoryView()) {
                                    HStack {
                                        Image(systemName: "clock.arrow.circlepath")
                                            .foregroundColor(.brandPrimary)
                                            .frame(width: 30)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Loan History")
                                                .font(Typography.body)
                                                .foregroundColor(.textPrimary)
                                            
                                            Text("View all past loans")
                                                .font(Typography.caption2)
                                                .foregroundColor(.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.textTertiary)
                                    }
                                    .padding(16)
                                    .background(Color.white)
                                    .cornerRadius(16)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        // Logout Button
                        Button(action: {
                            showLogoutAlert = true
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Log Out")
                                    .font(Typography.headline)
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
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: EditProfileView(
                        userName: user?.name ?? "",
                        userSchool: user?.school ?? "",
                        onSave: { newName, newSchool in
                            updateUserProfile(name: newName, school: newSchool)
                        }
                    )) {
                        Image(systemName: "pencil")
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadUserData()
            }
            .alert("Log Out", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Log Out", role: .destructive) {
                    logout()
                }
            } message: {
                Text("Are you sure you want to log out?")
            }
        }
    }
    
    private var userActiveLoans: [Loan] {
        guard let userEmail = user?.email else { return [] }
        return firebaseService.loans.filter {
            ($0.status == .active || $0.status == .overdue) &&
            $0.borrowerEmail == userEmail
        }
    }
    
    private func loadUserData() {
        firebaseService.fetchCurrentUser { fetchedUser in
            user = fetchedUser
            loadUserStats()
        }
        firebaseService.fetchLoans()
    }
    
    private func loadUserStats() {
        guard let userEmail = user?.email else { return }
        
        let userLoans = firebaseService.loans.filter { $0.borrowerEmail == userEmail }
        let activeLoans = userLoans.filter { $0.status == .active || $0.status == .overdue }.count
        let totalLoans = userLoans.count
        
        let onTimeLoans = userLoans.filter {
            $0.status == .returned &&
            $0.actualReturn ?? Date() <= $0.expectedReturn
        }.count
        
        let onTimeRate = totalLoans > 0 ? Int((Double(onTimeLoans) / Double(totalLoans)) * 100) : 100
        
        userStats = UserStats(
            activeLoans: activeLoans,
            totalLoans: totalLoans,
            onTimeRate: onTimeRate
        )
    }
    
    private func updateUserProfile(name: String, school: String) {
        guard let userId = user?.id else { return }
        
        firebaseService.db.collection("users").document(userId).updateData([
            "name": name,
            "school": school
        ]) { error in
            if let error = error {
                print("Error updating profile: \(error)")
            } else {
                firebaseService.fetchCurrentUser { updatedUser in
                    user = updatedUser
                }
            }
        }
    }
    
    private func logout() {
        do {
            try Auth.auth().signOut()
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = UIHostingController(rootView: LoginView())
                window.makeKeyAndVisible()
            }
        } catch {
            print("Error signing out: \(error)")
        }
    }
}

// MARK: - My Loan Row
struct MyLoanRow: View {
    let loan: Loan
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(loanColor.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "cube.box.fill")
                    .font(.subheadline)
                    .foregroundColor(loanColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(loan.equipmentName)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                Text("Due: \(formattedDate(loan.expectedReturn))")
                    .font(Typography.caption2)
                    .foregroundColor(dueDateColor)
            }
            
            Spacer()
            
            Text(statusText)
                .font(Typography.caption2)
                .fontWeight(.medium)
                .foregroundColor(loanColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(loanColor.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 8)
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
    
    private var dueDateColor: Color {
        if loan.status == .overdue {
            return .error
        }
        if Calendar.current.isDateInToday(loan.expectedReturn) {
            return .warning
        }
        return .textSecondary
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

// MARK: - User Stats Struct
struct UserStats {
    let activeLoans: Int
    let totalLoans: Int
    let onTimeRate: Int
}

#Preview {
    ProfileView()
}
