//
//  PrimaryButtonStyle.swift
//  Dacite-UI
//
//  The design's main action button: 44 pt, accent fill (or another tint), radius 10. Dims when pressed or disabled.
//

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent
    var textColor: Color = Theme.onAccent
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(tint, in: .rect(cornerRadius: 10))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
    static func primary(tint: Color, textColor: Color = Theme.onAccent) -> PrimaryButtonStyle {
        PrimaryButtonStyle(tint: tint, textColor: textColor)
    }
}
