//
//  Models.swift
//  SchoolShare2
//
//  Created on 24/03/2026.
//

import Foundation
import SwiftUI

// MARK: - School Model
struct School: Identifiable, Codable {
    let id: String
    let name: String
    let address: String?
    let contactPerson: String?
    let contactEmail: String?
    let contactPhone: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case address
        case contactPerson
        case contactEmail
        case contactPhone
    }
}

// MARK: - Equipment Model
struct Equipment: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let category: String
    let serialNumber: String
    let owningSchool: String
    let status: EquipmentStatus
    let imageUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case category
        case serialNumber
        case owningSchool
        case status
        case imageUrl
    }
}

enum EquipmentStatus: String, Codable {
    case available = "available"
    case checkedOut = "checkedOut"
    case maintenance = "maintenance"
    
    var displayText: String {
        switch self {
        case .available: return "Available"
        case .checkedOut: return "Checked Out"
        case .maintenance: return "Maintenance"
        }
    }
    
    var color: Color {
        switch self {
        case .available: return .statusAvailable
        case .checkedOut: return .statusCheckedOut
        case .maintenance: return .statusMaintenance
        }
    }
}

// MARK: - Loan Model
struct Loan: Identifiable, Codable {
    let id: String
    let equipmentId: String
    let equipmentName: String
    let equipmentOwner: String
    let borrowingSchool: String
    let borrowerName: String
    let borrowerEmail: String
    let checkoutDate: Date
    let expectedReturn: Date
    let actualReturn: Date?
    let status: LoanStatus
    let conditionAtCheckout: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case equipmentId
        case equipmentName
        case equipmentOwner 
        case borrowingSchool
        case borrowerName
        case borrowerEmail
        case checkoutDate
        case expectedReturn
        case actualReturn
        case status
        case conditionAtCheckout
    }
}

enum LoanStatus: String, Codable {
    case active = "active"
    case returned = "returned"
    case overdue = "overdue"
    
    var displayText: String {
        switch self {
        case .active: return "Active"
        case .returned: return "Returned"
        case .overdue: return "Overdue"
        }
    }
    
    var color: Color {
        switch self {
        case .active: return .statusCheckedOut
        case .returned: return .statusAvailable
        case .overdue: return .statusOverdue
        }
    }
}

// MARK: - User Model (renamed to avoid conflict with FirebaseAuth.User)
struct SchoolShareUser: Identifiable, Codable {
    let id: String
    let name: String
    let email: String
    let role: UserRole
    let school: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case role
        case school
    }
}

enum UserRole: String, Codable {
    case teacher = "teacher"
    case admin = "admin"
    case custodian = "custodian"
    case contactPerson = "contactPerson"
    
    var displayText: String {
        switch self {
        case .teacher: return "Teacher"
        case .admin: return "Admin"
        case .custodian: return "Custodian"
        case .contactPerson: return "Contact Person"
        }
    }
}

// MARK: - Dashboard Stats
struct DashboardStats {
    let activeLoans: Int
    let availableEquipment: Int
    let overdueLoans: Int
}

// MARK: - Alert Item
struct AlertItem: Identifiable {
    let id = UUID()
    let type: AlertType
    let title: String
    let message: String
    let schoolName: String?
    let dueDate: Date?
    
    enum AlertType {
        case overdue
        case maintenance
        case warning
    }
    
    var color: Color {
        switch type {
        case .overdue: return .error
        case .maintenance: return .warning
        case .warning: return .warning
        }
    }
    
    var icon: String {
        switch type {
        case .overdue: return "exclamationmark.circle.fill"
        case .maintenance: return "wrench.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
}

// MARK: - Recent Activity
struct RecentActivity: Identifiable {
    let id = UUID()
    let action: String
    let equipmentName: String
    let borrowerName: String
    let timestamp: Date
    let schoolName: String?
    
    var timeAgo: String {
        let interval = Date().timeIntervalSince(timestamp)
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
    }
}

// MARK: - Sample Data for Preview
extension Equipment {
    static var sampleEquipment: [Equipment] = [
        Equipment(
            id: "eq3dPrinter1",
            name: "3D Printer",
            description: "MakerBot Replicator+",
            category: "STEM",
            serialNumber: "MB-3342-X",
            owningSchool: "East High School",
            status: .checkedOut,
            imageUrl: nil
        ),
        Equipment(
            id: "eqSoccerGoals1",
            name: "Soccer Goals",
            description: "Set of 2",
            category: "Athletics",
            serialNumber: "SG-2024-001",
            owningSchool: "West Elementary School",
            status: .available,
            imageUrl: nil
        ),
        Equipment(
            id: "eqFloorScrubber1",
            name: "Floor Scrubber",
            description: "Tennant T7AMR",
            category: "Facilities",
            serialNumber: "FS-789-ABC",
            owningSchool: "East High School",
            status: .maintenance,
            imageUrl: nil
        )
    ]
}

extension Loan {
    static var sampleLoans: [Loan] = [
        Loan(
            id: "loan001",
            equipmentId: "eq3dPrinter1",
            equipmentName: "3D Printer",
            equipmentOwner: "East High School",
            borrowingSchool: "West Elementary School",
            borrowerName: "Tom Brown",
            borrowerEmail: "tom@west.edu",
            checkoutDate: Date().addingTimeInterval(-86400 * 7),
            expectedReturn: Date().addingTimeInterval(-86400 * 3),
            actualReturn: nil,
            status: .overdue,
            conditionAtCheckout: "Good condition, filament loaded"
        ),
        Loan(
            id: "loan002",
            equipmentId: "eqSoccerGoals1",
            equipmentName: "Soccer Goals",
            equipmentOwner: "West Elementary School", 
            borrowingSchool: "North High School",
            borrowerName: "Coach Miller",
            borrowerEmail: "miller@north.edu",
            checkoutDate: Date().addingTimeInterval(-86400 * 5),
            expectedReturn: Date().addingTimeInterval(86400 * 2),
            actualReturn: nil,
            status: .active,
            conditionAtCheckout: "Good condition"
        )
    ]
}

extension School {
    static var sampleSchools: [School] = [
        School(
            id: "eastHigh",
            name: "East High School",
            address: "123 Main St, Eastville",
            contactPerson: "Jane Smith",
            contactEmail: "jane@east.edu",
            contactPhone: "555-0101"
        ),
        School(
            id: "westElementary",
            name: "West Elementary School",
            address: "456 Oak Ave, Westville",
            contactPerson: "Tom Brown",
            contactEmail: "tom@west.edu",
            contactPhone: "555-0102"
        ),
        School(
            id: "northHigh",
            name: "North High School",
            address: "789 Pine St, Northville",
            contactPerson: "Sarah Lee",
            contactEmail: "sarah@north.edu",
            contactPhone: "555-0103"
        )
    ]
}

// MARK: - Borrow Request Model
struct BorrowRequest: Identifiable, Codable {
    let id: String
    let equipmentId: String
    let equipmentName: String
    let equipmentOwner: String
    let borrowerName: String
    let borrowerEmail: String
    let borrowerSchool: String
    let requestDate: Date
    let expectedReturn: Date
    var status: RequestStatus
    var notes: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case equipmentId
        case equipmentName
        case equipmentOwner
        case borrowerName
        case borrowerEmail
        case borrowerSchool
        case requestDate
        case expectedReturn
        case status
        case notes
    }
}

enum RequestStatus: String, Codable {
    case pendingBorrower = "pending_borrower"
    case pendingOwner = "pending_owner"
    case approved = "approved"
    case declined = "declined"
    
    var displayText: String {
        switch self {
        case .pendingBorrower: return "Awaiting School Approval"
        case .pendingOwner: return "Awaiting Equipment Owner"
        case .approved: return "Approved"
        case .declined: return "Declined"
        }
    }
}
