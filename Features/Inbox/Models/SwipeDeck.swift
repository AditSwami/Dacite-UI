//
//  SwipeDeck.swift
//  Dacite-UI
//
//  UI-only state for one visit of reviewing suggestions: which are on their way to the server and which were
//  put off until later. Nothing is saved, and InboxStore stays the source of what's in the inbox.
//

struct SwipeDeck {
    private var sent: [InboxItem.ID: SwipeChoice] = [:]
    private var postponed: [InboxItem.ID] = []

    /// The items in the order to show them: the ones put off go last.
    func ordered(_ items: [InboxItem]) -> [InboxItem] {
        items.filter { !postponed.contains($0.id) }
            + postponed.compactMap { id in items.first { $0.id == id } }
    }

    /// `ordered`, without the ones already sent.
    func waiting(_ items: [InboxItem]) -> [InboxItem] {
        ordered(items).filter { sent[$0.id] == nil }
    }

    /// What was sent for this suggestion, while the server hasn't answered.
    func choice(for id: InboxItem.ID) -> SwipeChoice? { sent[id] }

    /// Marks it as sent. False if it already was, so nothing is sent twice.
    mutating func send(_ id: InboxItem.ID, _ choice: SwipeChoice) -> Bool {
        guard sent[id] == nil else { return false }
        sent[id] = choice
        return true
    }

    /// The server answered: if the suggestion is still in the inbox, it shows again.
    mutating func finish(_ id: InboxItem.ID) {
        sent[id] = nil
    }

    mutating func postpone(_ id: InboxItem.ID) {
        postponed.removeAll { $0 == id }
        postponed.append(id)
    }
}
