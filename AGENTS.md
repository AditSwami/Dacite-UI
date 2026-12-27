# Agent guidelines — Dacite-UI

SwiftUI app, iOS 26+, Swift Observation. Read `SPEC.md` for what the app does.
These rules are not optional. If a change can't follow them, stop and ask.

## The three layers

```
View  ──reads / calls──▶  Store (State)  ──calls──▶  Repository  ──▶  APIClient ──▶ backend
```

| Layer | Folder | Does | Never |
|---|---|---|---|
| **View** | `Features/<F>/Views` | Displays what a store exposes; forwards taps to store methods. | Decide, validate, sort, filter, compute, call a repository, catch errors. |
| **Store / State** | `Features/<F>/State` | All business logic: holds data, validates, decides what happens, turns errors into messages (via `ErrorMessages`). `@Observable @MainActor final class`. | Import SwiftUI, build URLs, know about views. |
| **Repository** | `Features/<F>/Repository` | Sends and receives: one method per endpoint, returns models, throws `APIError`. Stateless `struct`. | Hold state, make decisions, word errors. |

**State is written by the owner.** Agents write only basic state (stored properties, simple
computed values that expose them, pass-through calls to a repository). Leave anything more as a
stub with `// TODO(Adit):` saying what it should do, and mention it when reporting back.
See `SPEC.md` → *Who builds the state*.

Allowed in a view: `@State` for UI-only state (a text field's draft, which rows are checked,
whether a sheet is open), layout math, and formatting a value for display.

## Files
- **One view per file.** The file is named after the view.
- **One kind of job per file.** Every function in a file serves the same purpose (loading and changing data, working out
  what screens show, talking to one set of endpoints…). When a type does more than one kind of job, give each its own
  file as an extension named `Type+Purpose.swift` (`TaskStore+Display.swift`).
- **Split by purpose, not by length.** There is no line limit: a file may go over 200 lines if it still does one job.
- **Encapsulate and keep things modular.** Break work into small, self-contained pieces with one clear responsibility.
  Keep everything `private` (or `private(set)`) unless another file needs it, and expose the smallest interface that works.
  In views, extract a subview into its own file once a part stands on its own.
- **One type per file, in the folder for its purpose.** Every plain struct or enum that holds data (request bodies,
  responses, counts, modes, options) gets its own file in a `Models/` folder: `Features/<F>/Models`, `App/Models` or
  `Core/<Area>/Models`. Never declare one inside a repository, store, form, view or client, not even as `private`.
- Only two things may sit inside another type: a piece of a model's own JSON (`CodingKeys`, a nested `Detail`), and a
  view's private UI-only enum (`AuthView.Field` for focus, `MessageLabel.Kind`).
- Every file starts with a header comment saying what it's for, in one or two lines.

## Where things go
```
App/            entry point, composition root (MyApp), RootView, MainTabView, AppRouter,
                screens that combine several features (TodayView), and SessionCoordinator, which
                runs steps that span stores (sign in → load everything, sign out → clear everything).
                A screen is not a feature. A store never calls another store; the coordinator does.
Core/
  Components/   reusable views used by 2+ features (SectionHeader, FilterChips, HeatCell…)
  Design/       Theme colors and shared view modifiers (daciteListStyle, daciteRows)
  Errors/       ErrorMessages (APIError, ErrorCode, ErrorContext, FieldError are in its Models)
  Formatting/   shared text formatting (DueDateText)
  Extensions/   small extensions on Foundation types
  Networking/   APIClient, JSON coding, date and error-body parsing
  Auth/         TokenStore, Keychain
  <Area>/Models/  that area's plain structs and enums (APIError, HTTPMethod, AuthToken, FilterOption…)
Features/<F>/
  Models/       every plain struct/enum of this feature, including request bodies (NewGoal, GoalUpdate)
  State/        stores and form state (business logic)
  Repository/   this feature's endpoints
  Views/        one view per file
```
- A component used by one feature lives in that feature's `Views`. When a second feature needs
  it, move it to `Core/Components`. Don't copy it.
- Before creating anything, search `Core/` for something that already does it.
- Make as few components as possible, each configurable through parameters, not variants.

## Adding a feature
1. `Models/` for the data → 2. `Repository/` for the endpoints → 3. `State/<F>Store.swift`: basic state only, `TODO(Adit)` stubs for the logic
→ 4. `Views/` → 5. create the store in `App/MyApp.swift` and `.environment(...)` it → 6. update `SPEC.md`.

## Errors
- Every failure is an `APIError` (the client guarantees it).
- Stores catch errors and expose a **ready-to-show `String?`** from `ErrorMessages.text(for:in:)`.
- Words for errors live **only** in `Core/Errors/ErrorMessages.swift`. New backend code →
  add it to `ErrorCode`, then a case in `ErrorMessages`. Backend source of truth:
  `../Dacite/Core/Service/Exceptions/Exceptions.py` and the `code=` values raised in each `Service.py`.
- A 401 outside sign-in means the session expired: call `UserStore.signOut(reason:)`.

## UI
- Native first: `List`/`Form`, `Picker(.segmented)`, `.glass` buttons, `ContentUnavailableView`,
  `ToolbarItem`, system edit-mode selection. Build a custom control only when no native one fits.
- Colors only from `Theme`. Text only in built-in text styles (`.largeTitle` … `.caption2`):
  no fixed font sizes, nothing below 11 pt, no manual tracking.
- Lists use `.daciteListStyle()` on the list and `.daciteRows()` on each section.
- Numbers that change use `.monospacedDigit()`. Every icon-only button has an `accessibilityLabel`.

## Configuration
Limits and tunable numbers are `static let` constants on the store that owns them
(`InboxStore.capacity`, `ContributionStore.weeksShown`…). Never hard-code them in a view.
List new ones in `SPEC.md` → Rules.

## Running
Build for the simulator the user already has open (`xcrun simctl list devices booted`), install with
`xcrun simctl install`, launch with `xcrun simctl launch`. Don't boot a separate simulator.
The backend runs at `http://127.0.0.1:8000`. Don't edit `../Dacite` without asking.
