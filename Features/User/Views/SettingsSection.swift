//
//  SettingsSection.swift
//  Dacite-UI
//
//  The Settings group on the Profile tab: the daily reminder and its time, and MCP connections.
//

import SwiftUI

struct SettingsSection: View {
    @Environment(UserPreferencesStore.self) private var profile

    var body: some View {
        Section {
            Toggle(isOn: reminderOn) {
                Label("Daily reminder", systemImage: "bell")
            }
            if profile.reminderOn {
                DatePicker(selection: reminderTime, displayedComponents: .hourAndMinute) {
                    Label("Time", systemImage: "clock")
                }
                .datePickerStyle(.compact)
            }
            NavigationLink {
                PlaceholderScreen(title: "MCP Connections", systemImage: "point.3.connected.trianglepath.dotted")
            } label: {
                Label("MCP Connections", systemImage: "point.3.connected.trianglepath.dotted")
            }
        } header: {
            Text("Settings")
        } footer: {
            if let error = profile.reminderError { MessageLabel(text: error) }
        }
        .daciteRows()
    }

    /// The switch shows the store's value; flipping it asks the store, which may refuse.
    private var reminderOn: Binding<Bool> {
        Binding(get: { profile.reminderOn },
                set: { on in Task { await profile.setReminder(on) } })
    }

    private var reminderTime: Binding<Date> {
        Binding(get: { profile.reminderTime },
                set: { time in Task { await profile.setReminderTime(time) } })
    }
}
