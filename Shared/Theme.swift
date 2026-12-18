//
//  Theme.swift
//  Dacite-UI
//
//  Colors from the Dacite v4 screens (Today, Goal, Inbox…): base #000000, accent #5E6AD2,
//  contrast 50. Surfaces and greys are the values those screens compute from the base.
//

import SwiftUI

enum Theme {
    static let background = Color(hex: 0x000000)   // base
    static let surface = Color(hex: 0x161616)      // cards, list groups, the tab control
    static let raised = Color(hex: 0x262626)       // inputs, selected pill, progress track, empty heat cells
    static let line = Color(hex: 0x1F1F1F)         // dividers inside cards

    static let textPrimary = Color(hex: 0xF0F0F0)
    static let textSecondary = Color(hex: 0xA1A1A1)
    static let textTertiary = Color(hex: 0x5D5D5D) // chevrons, empty checkboxes, field icons

    static let accent = Color(hex: 0x5E6AD2)       // actions only: buttons, selection, links
    static let onAccent = Color.white              // text on an accent fill
    static let accentText = Color(hex: 0x8D96E3)   // accent used as text on black (readable)
    static let good = Color(hex: 0x5FB98A)         // done, on pace
    static let bad = Color(hex: 0xF0707A)          // overdue, behind, errors
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension View {
    /// Dark list/form look used on every screen: app background behind grouped rows.
    func daciteListStyle() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.background)
    }

    /// Row fill for grouped sections (bg.surface). Apply to each Section.
    func daciteRows() -> some View {
        listRowBackground(Theme.surface)
    }
}
