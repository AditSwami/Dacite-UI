//
//  ProfileSettingsSection.swift
//  Dacite-UI
//
//  The Settings group on the Profile screen: notifications and MCP connections.
//

import SwiftUI

struct ProfileSettingsSection: View {
    @Environment(ProfileStore.self) private var profile

    var body: some View {
        Section {
            Toggle(isOn: notifications) {
                Label("Notifications", systemImage: "bell")
            }
            NavigationLink {
                PlaceholderScreen(title: "MCP Connections", systemImage: "point.3.connected.trianglepath.dotted")
            } label: {
                Label("MCP Connections", systemImage: "point.3.connected.trianglepath.dotted")
            }
        } header: {
            Text("Settings")
        } footer: {
            if let error = profile.notificationsError { MessageLabel(text: error) }
        }
        .daciteRows()
    }

    /// The switch shows the store's value; flipping it asks the store, which may refuse.
    private var notifications: Binding<Bool> {
        Binding(get: { profile.notificationsEnabled },
                set: { on in Task { await profile.setNotifications(on) } })
    }
}
