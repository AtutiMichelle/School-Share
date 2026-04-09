//
//  Topography.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import Foundation
//
//  Typography.swift
//  SchoolShare2
//
//  Created on 24/03/2026.
//

import SwiftUI

// MARK: - Font Styles
struct Typography {
    // MARK: - Headings
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .default)
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)
    static let title2 = Font.system(size: 24, weight: .semibold, design: .default)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    
    // MARK: - Body
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyBold = Font.system(size: 17, weight: .semibold, design: .default)
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
    static let subheadlineBold = Font.system(size: 15, weight: .semibold, design: .default)
    
    // MARK: - Captions & Small Text
    static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    static let footnoteBold = Font.system(size: 13, weight: .semibold, design: .default)
    static let caption1 = Font.system(size: 12, weight: .regular, design: .default)
    static let caption2 = Font.system(size: 11, weight: .regular, design: .default)
    
    // MARK: - Numbers & Stats
    static let statNumber = Font.system(size: 32, weight: .bold, design: .rounded)
    static let statLabel = Font.system(size: 14, weight: .medium, design: .default)
}

// MARK: - Text View Extensions
extension Text {
    func largeTitleStyle() -> some View {
        self.font(Typography.largeTitle)
            .foregroundColor(.textPrimary)
    }
    
    func title1Style() -> some View {
        self.font(Typography.title1)
            .foregroundColor(.textPrimary)
    }
    
    func title2Style() -> some View {
        self.font(Typography.title2)
            .foregroundColor(.textPrimary)
    }
    
    func title3Style() -> some View {
        self.font(Typography.title3)
            .foregroundColor(.textPrimary)
    }
    
    func headlineStyle() -> some View {
        self.font(Typography.headline)
            .foregroundColor(.textPrimary)
    }
    
    func bodyStyle() -> some View {
        self.font(Typography.body)
            .foregroundColor(.textSecondary)
    }
    
    func subheadlineStyle() -> some View {
        self.font(Typography.subheadline)
            .foregroundColor(.textSecondary)
    }
    
    func captionStyle() -> some View {
        self.font(Typography.caption1)
            .foregroundColor(.textTertiary)
    }
    
    func statNumberStyle() -> some View {
        self.font(Typography.statNumber)
            .foregroundColor(.cardValue)
    }
    
    func statLabelStyle() -> some View {
        self.font(Typography.statLabel)
            .foregroundColor(.textSecondary)
    }
}

// MARK: - View Modifier for Easy Use
struct LargeTitleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Typography.largeTitle)
            .foregroundColor(.textPrimary)
    }
}

struct Title1Modifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Typography.title1)
            .foregroundColor(.textPrimary)
    }
}

struct BodyStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Typography.body)
            .foregroundColor(.textSecondary)
    }
}

extension View {
    func largeTitleStyle() -> some View {
        modifier(LargeTitleModifier())
    }
    
    func title1Style() -> some View {
        modifier(Title1Modifier())
    }
    
    func bodyStyle() -> some View {
        modifier(BodyStyleModifier())
    }
}
