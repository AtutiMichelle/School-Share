//
//  DashboardView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var dashboardStats = DashboardStats(activeLoans: 0, availableEquipment: 0, overdueLoans: 0)
    @State private var alerts: [AlertItem] = []
    @State private var recentActivities: [RecentActivity] = []
    @State private var userName = ""
    @State private var userRole: UserRole = .teacher
    @State private var userSchool = ""
    
    private var timeBasedGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 0..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        default:
            return "Good evening"
        }
    }
    
    // Role-specific stats
    private var roleSpecificActiveLoans: Int {
        switch userRole {
        case .teacher:
            return firebaseService.loans.filter {
                $0.borrowerEmail == firebaseService.currentUser?.email &&
                ($0.status == .active || $0.status == .overdue)
            }.count
        case .contactPerson:
            return firebaseService.loans.filter {
                ($0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool) &&
                ($0.status == .active || $0.status == .overdue)
            }.count
        case .admin:
            return dashboardStats.activeLoans
        default:
            return dashboardStats.activeLoans
        }
    }
    
    private var roleSpecificAvailableEquipment: Int {
        switch userRole {
        case .teacher, .contactPerson:
            return firebaseService.equipment.filter { $0.status == .available }.count
        case .admin:
            return dashboardStats.availableEquipment
        default:
            return dashboardStats.availableEquipment
        }
    }
    
    private var roleSpecificOverdueLoans: Int {
        switch userRole {
        case .teacher:
            return firebaseService.loans.filter {
                $0.borrowerEmail == firebaseService.currentUser?.email &&
                $0.status == .overdue
            }.count
        case .contactPerson:
            return firebaseService.loans.filter {
                ($0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool) &&
                $0.status == .overdue
            }.count
        case .admin:
            return dashboardStats.overdueLoans
        default:
            return dashboardStats.overdueLoans
        }
    }
    
    // Role-specific alerts
    private var roleSpecificAlerts: [AlertItem] {
        switch userRole {
        case .teacher:
            let userLoans = firebaseService.loans.filter {
                $0.borrowerEmail == firebaseService.currentUser?.email &&
                $0.status == .overdue
            }
            return userLoans.map { loan in
                AlertItem(
                    type: .overdue,
                    title: "\(loan.equipmentName) overdue",
                    message: "Due \(formattedDate(loan.expectedReturn))",
                    schoolName: loan.equipmentOwner,
                    dueDate: loan.expectedReturn
                )
            }
        case .contactPerson:
            let schoolLoans = firebaseService.loans.filter {
                ($0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool) &&
                $0.status == .overdue
            }
            return schoolLoans.map { loan in
                AlertItem(
                    type: .overdue,
                    title: "\(loan.equipmentName) overdue",
                    message: "Borrowed by \(loan.borrowerName)",
                    schoolName: loan.borrowingSchool,
                    dueDate: loan.expectedReturn
                )
            }
        case .admin:
            return alerts
        default:
            return []
        }
    }
    
    // Role-specific recent activity
    private var roleSpecificActivities: [RecentActivity] {
        switch userRole {
        case .teacher:
            let userLoans = firebaseService.loans.filter {
                $0.borrowerEmail == firebaseService.currentUser?.email
            }.prefix(5)
            return userLoans.map { loan in
                RecentActivity(
                    action: "borrowed",
                    equipmentName: loan.equipmentName,
                    borrowerName: loan.borrowerName,
                    timestamp: loan.checkoutDate,
                    schoolName: loan.equipmentOwner
                )
            }
        case .contactPerson:
            let schoolLoans = firebaseService.loans.filter {
                $0.borrowingSchool == userSchool || $0.equipmentOwner == userSchool
            }.prefix(5)
            return schoolLoans.map { loan in
                RecentActivity(
                    action: loan.borrowingSchool == userSchool ? "borrowed from" : "borrowed by",
                    equipmentName: loan.equipmentName,
                    borrowerName: loan.borrowerName,
                    timestamp: loan.checkoutDate,
                    schoolName: loan.borrowingSchool == userSchool ? loan.equipmentOwner : loan.borrowingSchool
                )
            }
        case .admin:
            return recentActivities
        default:
            return []
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        // Header
                        headerSection
                        
                        // Stats Cards
                        if firebaseService.isLoading {
                            ProgressView()
                                .tint(.brandPrimary)
                                .padding()
                        } else {
                            statsSection
                        }
                        
                        // Alerts Section (only if there are alerts)
                        if !roleSpecificAlerts.isEmpty {
                            alertsSection
                        }
                        
                        // Quick Actions
                        quickActionsSection
                        
                        // Recent Activity
                        if !roleSpecificActivities.isEmpty {
                            recentActivitySection
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.lg)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                loadUserInfo()
                loadData()
            }
        }
    }
    
    // MARK: - Load Data
    private func loadData() {
        firebaseService.fetchDashboardStats { stats in
            if let stats = stats {
                dashboardStats = stats
            }
        }
        
        firebaseService.fetchAlerts { fetchedAlerts in
            alerts = fetchedAlerts
        }
        
        firebaseService.fetchRecentActivity { fetchedActivities in
            recentActivities = fetchedActivities
        }
        
        firebaseService.fetchLoans()
        firebaseService.fetchEquipment()
    }
    
    private func loadUserInfo() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userName = user.name
                userRole = user.role
                userSchool = user.school
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("\(timeBasedGreeting), \(userName)! 👋")
                    .font(Typography.title1)
                    .foregroundColor(.textPrimary)
                
                Text(roleSubtitle)
                    .font(Typography.body)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            HStack(spacing: Spacing.md) {
                Button(action: {}) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.title3)
                            .foregroundColor(.textSecondary)
                        
                        if roleSpecificAlerts.count > 0 {
                            Circle()
                                .fill(Color.error)
                                .frame(width: 8, height: 8)
                                .offset(x: 4, y: -4)
                        }
                    }
                }
                
                Button(action: {}) {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundColor(.brandPrimary)
                }
            }
        }
    }
    
    private var roleSubtitle: String {
        switch userRole {
        case .teacher:
            return "Here's your borrowing summary"
        case .contactPerson:
            return "Manage your school's equipment"
        case .admin:
            return "Here's what's happening district-wide"
        default:
            return "Here's what's happening today"
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: Spacing.md) {
            StatCard(
                value: "\(roleSpecificActiveLoans)",
                label: "Active Loans",
                icon: "clock.fill",
                gradientStart: Color(hex: "#3B82F6"),
                gradientEnd: Color(hex: "#60A5FA")
            )
            
            StatCard(
                value: "\(roleSpecificAvailableEquipment)",
                label: "Available Equipment",
                icon: "cube.box.fill",
                gradientStart: Color(hex: "#10B981"),
                gradientEnd: Color(hex: "#34D399")
            )
            
            StatCard(
                value: "\(roleSpecificOverdueLoans)",
                label: "Overdue Loans",
                icon: "exclamationmark.triangle.fill",
                gradientStart: Color(hex: "#EF4444"),
                gradientEnd: Color(hex: "#F87171")
            )
        }
        .frame(height: 140)
    }
    
    // MARK: - Alerts Section
    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundColor(.warning)
                    Text("ALERTS")
                        .font(Typography.headline)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all alerts
                }
                .font(Typography.subheadline)
                .foregroundColor(.brandPrimary)
            }
            
            VStack(spacing: Spacing.sm) {
                ForEach(roleSpecificAlerts) { alert in
                    AlertBanner(alert: alert)
                }
            }
        }
        .padding(Spacing.lg)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("QUICK ACTIONS")
                .font(Typography.headline)
                .foregroundColor(.textPrimary)
            
            HStack(spacing: Spacing.md) {
                QuickActionButton(
                    icon: "qrcode.viewfinder",
                    label: "Scan QR",
                    color: Color(hex: "#3B82F6"),
                    action: {}
                )
                
                QuickActionButton(
                    icon: "plus.circle",
                    label: "New Loan",
                    color: Color(hex: "#10B981"),
                    action: {}
                )
                
                QuickActionButton(
                    icon: "plus.square",
                    label: "Add Item",
                    color: Color(hex: "#8B5CF6"),
                    action: {}
                )
            }
        }
        .padding(Spacing.lg)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.subheadline)
                        .foregroundColor(.brandPrimary)
                    Text("RECENT ACTIVITY")
                        .font(Typography.headline)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all activity
                }
                .font(Typography.subheadline)
                .foregroundColor(.brandPrimary)
            }
            
            VStack(spacing: Spacing.md) {
                ForEach(roleSpecificActivities) { activity in
                    ActivityRow(activity: activity)
                }
            }
        }
        .padding(Spacing.lg)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Stat Card Component (Same as before)
struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let gradientStart: Color
    let gradientEnd: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        colors: [gradientStart, gradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text(label)
                    .font(Typography.caption1)
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 140)
        .padding(Spacing.md)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Quick Action Button (Same as before)
struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(16)
                
                Text(label)
                    .font(Typography.caption1)
                    .foregroundColor(.textPrimary)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Alert Banner (Same as before)
struct AlertBanner: View {
    let alert: AlertItem
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Circle()
                .fill(alert.color.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: alert.icon)
                        .foregroundColor(alert.color)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(alert.title)
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                
                Text(alert.message)
                    .font(Typography.caption1)
                    .foregroundColor(.textSecondary)
                
                if let schoolName = alert.schoolName {
                    HStack(spacing: Spacing.xxs) {
                        Image(systemName: "building.2")
                            .font(.caption2)
                        Text(schoolName)
                            .font(Typography.caption2)
                    }
                    .foregroundColor(.textTertiary)
                }
            }
            
            Spacer()
        }
        .padding(Spacing.sm)
        .background(Color.backgroundPrimary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Activity Row (Fixed for better display)
struct ActivityRow: View {
    let activity: RecentActivity
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.brandPrimary, Color.brandPrimary.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48, height: 48)
                .overlay(
                    Text(String(activity.borrowerName.prefix(1)))
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                // Borrower name and action - no truncation
                Text("\(activity.borrowerName) \(activity.action) \(activity.equipmentName)")
                    .font(Typography.subheadlineBold)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                // School name
                if let schoolName = activity.schoolName {
                    HStack(spacing: 4) {
                        Image(systemName: "building.2")
                            .font(.caption2)
                        Text(schoolName)
                            .font(Typography.caption2)
                    }
                    .foregroundColor(.textTertiary)
                }
            }
            
            Spacer(minLength: Spacing.sm)
            
            // Time badge
            Text(activity.timeAgo)
                .font(Typography.caption2)
                .foregroundColor(.textTertiary)
                .padding(.horizontal, Spacing.xs)
                .padding(.vertical, Spacing.xxs)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
                .lineLimit(1)
        }
        .padding(.vertical, Spacing.xs)
    }
}

// MARK: - Preview
#Preview {
    DashboardView()
}
