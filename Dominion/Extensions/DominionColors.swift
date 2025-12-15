//
//  DominionColors.swift
//  Dominion
//
//  Color definitions for dark financial dashboard aesthetic
//

import SwiftUI

struct DominionColors {
    // Background colors
    static let backgroundDark = Color(hex: "0D0D0D")
    static let backgroundCard = Color(hex: "1A1A1A")
    static let backgroundElevated = Color(hex: "242424")

    // Accent colors
    static let accentGreen = Color(hex: "00FF88")
    static let accentRed = Color(hex: "FF3B3B")
    static let accentYellow = Color(hex: "FFD700")
    static let accentBlue = Color(hex: "4DABF7")

    // Text colors
    static let textPrimary = Color(hex: "FFFFFF")
    static let textSecondary = Color(hex: "888888")
    static let textMuted = Color(hex: "555555")

    // Chart colors
    static let chartGreen = Color(hex: "00FF88").opacity(0.8)
    static let chartRed = Color(hex: "FF3B3B").opacity(0.8)
    static let chartGrid = Color(hex: "333333")

    // Gradients
    static let successGradient = LinearGradient(
        colors: [Color(hex: "00FF88"), Color(hex: "00CC6A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let failureGradient = LinearGradient(
        colors: [Color(hex: "FF3B3B"), Color(hex: "CC0000")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color(hex: "1A1A1A"), Color(hex: "0D0D0D")],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Color Extension for Hex Support
extension Color {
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
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
