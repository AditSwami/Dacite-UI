//
//  Theme.swift
//  Dacite-UI
//
//  The app's colors, built from five: near-black brown #0E0B09, Coffee Bean #1A1411, Alabaster Grey #E8E8E8,
//  blue #9AD0DE and Scarlet Rush #DA2C38. The other browns and greys are steps between them.
//

import SwiftUI

enum Theme {
    static let background = Color(hex: 0x0E0B09)   // page background: reads as black, with a hint of brown
    static let surface = Color(hex: 0x1A1411)      // Coffee Bean: cards, list groups, the tab control
    static let raised = Color(hex: 0x2B2320)       // inputs, selected pill, progress track, empty heat cells
    static let line = Color(hex: 0x28201D)         // dividers inside cards

    static let textPrimary = Color(hex: 0xE8E8E8)  // Alabaster Grey
    static let textSecondary = Color(hex: 0xB5A9A2)
    static let textTertiary = Color(hex: 0x7D6C62) // chevrons, empty checkboxes, field icons

    static let accent = Color(hex: 0x9AD0DE)       // buttons, selection, links, activity
    static let onAccent = background               // text on an accent fill; white is too faint on this blue
    static let accentText = accent                 // accent used as text (readable on both browns)
    static let good = Color(hex: 0x5FB98A)         // done, on pace
    static let bad = Color(hex: 0xDA2C38)          // Scarlet Rush: overdue and behind-pace icons, destructive buttons
    static let onBad = Color.white                 // text on a red fill
    static let badText = Color(hex: 0xEE6C75)      // lighter red for small text; Scarlet is too dark on brown
}
