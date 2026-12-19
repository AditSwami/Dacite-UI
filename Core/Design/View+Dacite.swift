//
//  View+Dacite.swift
//  Dacite-UI
//
//  The few modifiers every screen shares. Change the app's list look here, once.
//

import SwiftUI

extension View {
    /// Dark list/form look used on every screen: app background behind grouped rows.
    func daciteListStyle() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.background)
            .listSectionSpacing(20)
            .environment(\.defaultMinListRowHeight, 44)
    }

    /// Row fill for grouped sections. Apply to each Section.
    func daciteRows() -> some View {
        listRowBackground(Theme.surface)
    }
}
