//
//  Colors.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import Foundation

import SwiftUI

extension Color {
    // MARK: - Brand Colors (Define once - change these to update whole app)
    static let brandPrimary = Color(hex: "#3B82F6")      // Pastel Blue
    static let brandPrimaryLight = Color(hex: "#DBEAFE") // Light Background
    static let brandPrimaryDark = Color(hex: "#1E40AF")  // Darker Blue
    
    // MARK: - Semantic Colors (Used throughout the app)
    static let cardValue = brandPrimary
    static let cardBackground = brandPrimaryLight
    static let iconTint = brandPrimary
    static let buttonBackground = brandPrimaryLight
    
    // MARK: - Status Colors (Based on your database)
    static let statusAvailable = Color.green
    static let statusCheckedOut = Color.orange
    static let statusMaintenance = Color.red
    static let statusOverdue = Color.red
    static let statusOnTime = Color.green
    static let statusDueToday = Color.yellow
    
    // MARK: - Semantic Colors
    static let success = Color.green
    static let warning = Color.yellow
    static let error = Color.red
    static let info = Color.blue
    
    // MARK: - System Colors (Apple Standards)
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)
    static let textTertiary = Color(.tertiaryLabel)
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    static let backgroundTertiary = Color(.tertiarySystemBackground)
    static let separator = Color(.separator)
    
    // MARK: - Hex Color Initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
