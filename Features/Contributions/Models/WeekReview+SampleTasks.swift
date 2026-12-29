//
//  WeekReview+SampleTasks.swift
//  Dacite-UI
//
//  The made-up goals and finished tasks behind `WeekReview.sample`.
//

import Foundation

extension WeekReview {
    static let sampleGoals: [(id: Int, title: String)] = [
        (1, "Run a half marathon"), (2, "Ship Dacite"), (3, "Learn Spanish")
    ]

    /// `day` is 0–6 from the week's first day; rows are in day order. This week first, then going back.
    static let sampleWeeks: [[(gid: Int, day: Int, title: String)]] = [
        [
            (1, 0, "Easy 5 km run"), (2, 0, "Fix the sign-in error message"),
            (2, 1, "Sketch the Review tab"), (1, 1, "Stretch and foam roll"),
            (2, 2, "Connect the inbox endpoint"), (2, 2, "Write the release notes")
        ],
        [
            (1, 0, "Long run, 12 km"), (3, 0, "Review 30 flashcards"), (2, 1, "Design the empty states"),
            (3, 1, "Finish lesson 8"), (1, 2, "Interval training"), (2, 2, "Add swipe to delete"),
            (2, 2, "Fix the heat map spacing"), (3, 3, "Listen to a Spanish podcast"), (1, 3, "Easy 6 km run"),
            (2, 4, "Build the goal page"), (3, 4, "Practice the past tense"), (2, 5, "Test on a real phone"),
            (1, 5, "Hill repeats"), (3, 6, "Write five sentences")
        ],
        [
            (1, 0, "Long run, 10 km"), (2, 1, "Plan the next release"), (3, 1, "Finish lesson 7"),
            (2, 2, "Tidy the settings screen"), (1, 2, "Easy 5 km run"), (2, 3, "Add the profile photo"),
            (3, 4, "Learn food vocabulary"), (1, 4, "Tempo run, 4 km"), (2, 5, "Update the app icon")
        ],
        [
            (2, 0, "Set up the task list"), (1, 0, "Buy running shoes"), (2, 1, "Add goal progress bars"),
            (2, 1, "Handle offline errors"), (1, 2, "Easy 4 km run"), (2, 2, "Write the sign-up form"),
            (2, 3, "Refresh the color palette"), (1, 3, "Stretching routine"), (2, 4, "Cache the heat map"),
            (1, 5, "Long run, 8 km"), (2, 5, "Polish the tab bar"), (2, 6, "Fix a date bug")
        ]
    ]
}
