//
//  DueDateText.swift
//  Dacite-UI
//
//  How due dates read everywhere in the app: "Due today", "2 days overdue", "Due Tue, Dec 22".
//

import Foundation

enum DueDateText {
    static func string(for due: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: due)).day ?? 0
        switch days {
        case ..<(-1): return "\(-days) days overdue"
        case -1: return "1 day overdue"
        case 0: return "Due today"
        case 1: return "Due tomorrow"
        default: return "Due " + due.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }

    static func isOverdue(_ due: Date, now: Date = .now, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: due) < calendar.startOfDay(for: now)
    }
}
