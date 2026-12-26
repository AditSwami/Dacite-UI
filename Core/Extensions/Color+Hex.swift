//
//  Color+Hex.swift
//  Dacite-UI
//
//  Makes a color from a hex value, like 0x5E6AD2.
//

import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
