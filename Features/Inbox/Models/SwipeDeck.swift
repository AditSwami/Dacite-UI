//
//  SwipeDeck.swift
//  Dacite-UI
//
//  UI-only state for the Up next card: which suggestions are on their way to the server and which were put
//  off until later. Nothing is saved, and InboxStore stays the source of what's in the inbox.
//

struct SwipeDeck {
    private var sent: [InboxItem.ID: SwipeChoice] = [:]
    private var postponed: [InboxItem.ID] = []

    /// The items still to decide, in their own order: all but the ones already sent.
    func waiting(_ items: [InboxItem]) -> [InboxItem] {
        items.filter { sent[$0.id] == nil }
    }

    /// The one to put up next: the first not put off, else the one put off longest ago.
    func next(_ items: [InboxItem]) -> InboxItem? {
        let waiting = waiting(items)
        return waiting.first { !postponed.contains($0.id) }
            ?? postponed.lazy.compactMap { id in waiting.first { $0.id == id } }.first
    }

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
