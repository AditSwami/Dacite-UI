//
//  ReceivedDateText.swift
//  Dacite-UI
//
//  When something arrived, worded like Mail: "9:41 AM" today, then "Yesterday", "Tuesday", "12/18/26".
//

import Foundation

enum ReceivedDateText {
    static func string(for received: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: received), to: calendar.startOfDay(for: now)).day ?? 0
        switch days {
        case ...0: return received.formatted(date: .omitted, time: .shortened)
        case 1: return "Yesterday"
        case 2...6: return received.formatted(.dateTime.weekday(.wide))
        default: return received.formatted(.dateTime.year(.twoDigits).month(.defaultDigits).day())
        }
    }
}
