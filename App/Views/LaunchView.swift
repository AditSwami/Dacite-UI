//
//  LaunchView.swift
//  Dacite-UI
//
//  Shown while the saved session is checked. Matches the system launch screen, so the two look like one.
//

import SwiftUI

struct LaunchView: View {
    var body: some View {
        ZStack {
            Color(.launchBackground)
            Image(.launchMark)
                .accessibilityLabel("Dacite")
        }
        .ignoresSafeArea()
    }
}
