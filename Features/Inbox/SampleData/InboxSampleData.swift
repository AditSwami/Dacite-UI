//
//  InboxSampleData.swift
//  Dacite-UI
//
//  13 suggestions: 10 fill the inbox, 3 wait in the queue.
//

import Foundation

enum InboxSampleData {
    static let items: [InboxItem] = [
        item("Draft onboarding email", "Welcome new Dacite users and point them at their first goal, with a short checklist they can finish in five minutes.", 1, "Dacite"),
        item("Interview 3 ops managers", "Book calls from the B2B shortlist.", 1, "B2B"),
        item("Fix TestFlight crash on launch", "Yoopa build 14 crashes on older phones when the pact list is empty and the cache hasn't been warmed yet.", 0, "Yoopa"),
        item("Plan v1 launch post", "Outline the story for the launch.", 4, "Dacite"),
        item("Add goal deadlines to the API", "Expose deadline and status on GET /goals so the app can rank goals.", 2, "Dacite"),
        item("Record a Yoopa demo", "60 seconds, for the TestFlight invite.", 3, "Yoopa"),
        item("Summarize B2B interview notes", "Pull the three loudest problems out of this week's calls and rank them by how often they came up.", 2, "B2B"),
        item("Write privacy policy", "Needed before App Store review.", 6, "Dacite"),
        item("Set up crash reporting", "Pick a tool and add it to both apps.", 5, "Yoopa"),
        item("Price the Dacite Pro tier", "Compare three competitors and pick a starting price.", 7, "Dacite"),
        item("Clean up the task schema", "Drop unused columns before launch.", 8, "Dacite"),
        item("Design the weekly review screen", "Sketch how last week's progress and next week's focus fit on one page.", 9, "Dacite"),
        item("Email beta testers", "Ask the first ten users what confused them.", 10, "Yoopa"),
    ]

    private static func item(_ title: String, _ detail: String, _ dueInDays: Int, _ goal: String) -> InboxItem {
        InboxItem(title: title, detail: detail, due: .daysFromToday(dueInDays), goalName: goal)
    }
}
