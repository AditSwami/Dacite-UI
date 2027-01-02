# Dacite — App Spec

Dacite turns long-term goals into today's tasks. The iOS app (this repo) talks to the FastAPI
backend in `../Dacite` (Postgres). This file says **what the app does**; `AGENTS.md` says **how the
code is written**.

Status legend: ✅ live against the backend · 🧪 built, but empty until its endpoint is wired · ⏳ not built yet

## Who builds the state
The owner (Adit) implements the state layer (`Features/<F>/State`). Agents may write **basic
state only**: stored properties, simple computed values that expose them, and methods that pass
straight through to a repository. Anything beyond that (validation, ranking, filtering, rules,
error handling, optimistic updates) is left for the owner: add a stub with a `// TODO(Adit):`
comment saying what it should do, and mention it when reporting back.

## Keep changes small
The owner reviews every change, so agents work in **small, reviewable steps**: one concern per
change, touching as few files as possible. When a request is big (several fixes, a refactor, a
new screen), split it up: do the first piece, report it, and wait for the go-ahead before the
next. Don't bundle unrequested cleanups or renames into a change; mention them as suggestions instead.

---

## Screens

### Sign in / Create account ✅
- Shown whenever there is no signed-in user. On launch, `LaunchView` (same look as the system launch screen)
  stays up until the saved session is checked, then the tabs or this page appear.
- The 30-day refresh token is saved in the Keychain (`TokenStore`) and removed on sign-out; the 1-hour access
  token stays in memory. `UserStore.launchSignIn()` signs in with it on launch; a 401 signs out.
- A request refused with a 401 while the app is open renews the tokens and is sent once more; requests failing together
  share one renewal. If the refresh token is refused too (or the repeated request is), the user is signed out. A renewal
  that fails for any other reason (offline, server down) shows that error and keeps them signed in.
- Native segmented picker switches Sign In ⇄ Create Account. One form card, one primary button.
- Create Account checks before sending: username 3–50 characters, password ≥ 8, passwords match.
- Server errors appear under the fields in plain words (see *Errors*).
- Sign in, sign up and sign out go through `SessionCoordinator` (`App/`), which then loads
  contributions, goals, today's tasks and the inbox side by side, then every goal's tasks, and clears them on sign-out,
  including when the session has expired.

### Today 🧪
Not a feature: a screen (`App/TodayView.swift`) built from the Contributions, Inbox, Goals and
Tasks features. Pulling down reloads contributions, goals and today's tasks. Top to bottom:
1. **Header** — native navigation bar: large "Today" title with the date (e.g. Friday, December 18) as its subtitle; collapses to an inline title on scroll. Archive button in the toolbar → Queue.
2. **Contributions** — heat map of tasks completed, last 20 weeks, one column per week (Sun–Sat, no row labels).
   Short month names (Sep, Oct…) run along the top, each over the week holding the 1st.
   A day is only what the server sends, `{date, count}`; its shade, "today" and "future" are worked out by
   `ContributionStore`. It always covers all goals.
   If it can't be fetched, a random sample map shows behind frosted glass: "Could not pull contribution graph".
   Today's square is outlined; future days are faded. Legend ("Less … More") under the card.
3. **Inbox is full** — shown **only when the inbox holds 10 suggestions**. Says how many wait in the
   queue. Tapping it switches to the Inbox tab.
4. **Goals** — ordered **least worked first**: fewest tasks completed in the last 7 days, ties broken
   by longest time since last worked on. Each row: title, done/total, progress bar, due date, on/behind
   pace. Pressing and holding a row offers **Edit** (→ Edit Goal) and **Delete**, which asks first. Deleting removes
   the goal, its tasks and its inbox suggestions for good; the contribution counts stay. If it fails, the reason shows
   above the goals. A goal that is behind pace and has had no task done for 5+ days shows a small red
   "Untouched for N days" warning. On-pace goals never show it.
   - **done** is every task ever completed for the goal (`completed_tasks`); **total** is done plus its open tasks
     (not done or deleted). Shows "–", with an empty bar, until both are known.
   - Today keeps the goal rows in one grouped card with native separators. If an active goal has at least one
     completed task and none open, one **Goal N complete. Tap to finish** tab sits above the card. It numbers the first
     eligible goal by its current position in the active list. Its accessibility label and confirmation name the goal by title.
     Its dialog offers **Finish Goal** and **Cancel**, and warns when that goal has pending task changes.
     Confirming ends Undo for that goal alone, waits for its pending task requests, and checks the current progress
     before closing the goal. If a task is open again, the goal stays active. Once the server confirms the close,
     the goal leaves Today and frees an active slot. If closing fails, the goal stays active and the reason shows above the goals.
5. **Focus** — today's tasks, in the same rows as a goal's page, but with the due date and the goal each is from as two tiles side by side. Checkbox completes a task (haptic); overdue tasks are red.
   Completing draws a line through the title; swiping a task right completes it too, and left deletes it. Either can be undone for 5 minutes, from the
   bar above the tab bar or by tapping the checkbox again; leaving the app ends that time early.
   - **Completing** tells the server at once and counts in the contributions (heat map, goal line; Review fetches again when shown) and, with the tick,
     in its goal's done/total. Undoing calls
     `/tasks/undoComplete/{tid}` and takes it back out; if that fails the task stays done, with the reason shown and
     another 5 minutes to retry. After that the task stays in the list as done and can't be unticked.
   - **Deleting** also tells the server at once. The task stays in the list, crossed out with a trash can for a checkbox,
     until the 5 minutes are up, when the server deletes it for good. Undoing calls `/tasks/undoComplete/{tid}` too.
     ⏳ After a reload it still shows as deleted, but can't be undone yet.
   - Tasks already completed or deleted can't be swiped to delete: the server refuses it.
   - If completing or deleting fails, the task is put back, with the reason shown.
   - Tasks the server sends as already done (`status` is true) show ticked and crossed out, and are never red.

With no active goals or no tasks, that section shows samples behind frosted glass (`FrostedPlaceholder`) with a
message. Only Goals has a button, **Add goal**.

With at least one goal, a **quick add** bar ("Add a task", `QuickAddBar`) sits at the bottom. While in use it shows a goal
picker (first active goal by default) and a due date (today). Return adds the task and keeps the keyboard up. The undo bar
sits above it.

### Goal 🧪
Opened by tapping a goal in Today. Pulling down reloads its tasks and progress line. The quick add bar (see *Today*)
sits at the bottom, without the goal picker: its tasks go to this goal. Top to bottom:
1. **Title** — the goal's title in large text at the top of the page (wraps, never cut off). **+** in the toolbar → Add Task with this goal picked; **Edit** → Edit Goal.
2. **Due date** — "Due today", "Due Tue, Dec 22"… (`DueDateText`), in the same style as the date under "Today".
3. **Description** — plain text under the date, in the same muted color, no card or heading; left out when empty.
4. **Progress line** — a small accent-colored line with no axes: tasks completed for this goal per day over the last 60 days,
   from `/logs/goalmap`. Busy days are bright, quiet ones fade; nothing done yet is a flat line. The line runs on a little past both ends and fades away; real days are never faded.
   ⏳ Errors are a stub (`ContributionStore.loadGoalDays(for:)`): a failed fetch shows no line.
5. **Tasks** — one card per stretch of time, styled like Today's Goals: Overdue, Today, Tomorrow, Next 7 days,
   Next 30 days, 30+ days (empty ones are left out, soonest first). There is no "Tasks" heading. Each task: checkbox,
   title, due date (overdue is red) and a chevron. Completing, deleting and undoing work as in Today's Focus; tapping the rest
   opens the task's page.
   With no tasks: "No tasks available right now". From `/tasks/get/forGoal/{gid}`.
   ⏳ Errors are a stub (`TaskStore.loadTasks(for:)`): a failed fetch keeps the spinner.

### Task 🧪
Opened by tapping a task in Today's Focus or on a goal's page. Laid out like the top of a goal's page
(`PageHeader`): title in large text, due date (red when overdue), then the description, left out when empty.
**Done**, under the description, completes the task as in Today's Focus and then reads "Completed", greyed out; the
undo bar puts the task back. If completing fails, the reason shows above the button.
**Edit** in the toolbar → Edit Task; greyed out once the task is completed or deleted, because the backend refuses the change.

### Edit Task 🧪
Opened from **Edit** on a task's page, filled in with what the task has now. Looks like Add Task: title, description
and due date (date only), with **Save** at the bottom.
Save sends the title, description and due date to `/tasks/update` and closes once the server accepts. The change shows
in every list and on the task's page, including Focus when the task is moved to today. If it fails, the reason shows
under the due date.
⏳ The field rules in `TaskForm` are stubs.
⏳ Changing the task's goal isn't possible: `/tasks/update` doesn't accept `gid`.

### Edit Goal 🧪
Opened from **Edit** on a goal's page, filled in with what the goal has now. Looks like Add Goal: title, description
and due date (date only), with **Save** at the bottom.
Save sends the title, description and due date to `/goals/update` (never the status) and closes once the server
accepts. The change shows on the goal's page and everywhere the goal is listed. If it fails, the reason shows under
the due date.
⏳ The field rules in `GoalForm` are stubs.

### Add Goal 🧪
Opened from the **+** in Today's Goals header, or the **Add goal** button when there are no goals. The cursor starts in the title. Title and
description are separate fields with their own headers, then the due date (date only). Three buttons below; greyed out
when they can't be used:

| Active goals | Save | Add to Queue | Replace Goal (red) |
|---|---|---|---|
| 0–2 | on | on | off |
| 3 (full) | off | on | on |

**Save** and **Add to Queue** send the goal and close the page once the server accepts it; if it doesn't, the reason
shows under the due date.
**Replace Goal** requires a valid title and due date. A native dialog lists the eligible active goals in Today's
order. Picking a title confirms the replacement. Cancel leaves the draft and goals as they were.

The server moves the picked goal to the queue, then creates the new goal as active. Today and Queue show the
change once the requests settle. The queued goal keeps its tasks and completed count. Its due and overdue tasks
can still appear in Focus, which uses task due dates across goals.

If moving the goal fails, the app stops. If creation fails, it tries to restore the old goal to active. If it
stays queued, the reason under the due date says so. The draft stays filled in after a failure. If a reply goes
missing, the app checks the server's goal list before deciding whether to restore the old goal. If the check is
unavailable, the app asks the user to refresh Today and check the Queue before retrying.

⏳ The shared field rules in `GoalForm` are stubs.

### Queue 🧪
Opened from the archive button in Today's toolbar. Lists the queued goals in the server's order, laid out like the
Inbox without the goal tile: title, two-line description and a due date tile. A search bar (always shown) matches the
title or description. Tapping a goal opens its page; pulling down reloads the goals.
With fewer than 3 active goals, each row has a small **Start** button (the rest of the row still opens the goal). It asks
first (**Start Goal** / **Cancel**), then sends status `active`. The goal leaves the queue and shows on Today once the server
accepts; nothing is ever started automatically. A goal being started already takes its place, so quick taps can't pass the
limit. With every place taken there are no Start buttons, and a line says a goal must be finished first. If starting
fails, the goal stays queued and the reason shows at the top of this page.

### Add Task 🧪
Opened from the **+** on a goal's page (that goal starts picked). Looks like Add Goal: title and description with
their own headers, then the due date (date only) and the goal it's for. The cursor starts in the title.
**Same day** lists the other tasks, from every goal, due on the chosen date, styled like Focus tasks but with only the title and a tile naming the goal (`/tasks/get/forGoal/{gid}` for each goal).
**Save** is at the bottom, greyed out until a goal is picked. The new task shows on its goal's page, and in Focus if
due today. If it can't be saved, the reason shows under the goal.

⏳ The field rules in `TaskForm` are stubs.
Until every goal's tasks have loaded, Same day says "Can’t check for other tasks yet" (`TaskStore.tasks(dueOn:for:)`).

### Inbox 🧪
- Suggested tasks waiting for review, **newest first** (the backend sorts them). **At most 10 are shown.** Extra suggestions wait in a queue
  (never deleted) and move up as items are accepted or dismissed.
  ⏳ The backend has no queue: it refuses an 11th suggestion.
- Loaded with everything else on sign-in and launch, and by pulling down, from `/inbox/getAll`.
  A failed fetch keeps the suggestions already loaded and shows an error.
- A search bar (always shown) and goal tabs (**All** plus each goal's short name) narrow the list.
  Search matches titles or descriptions within the visible suggestions, ignoring case and surrounding whitespace.
- Laid out like Mail: rows run edge to edge with thin dividers, not in a card. Each message: bold title with the
  date it arrived (`ReceivedDateText`) and a chevron on the right, a two-line description (ends in "…"), then small
  capsule tiles: the goal it belongs to (a set width; long names end in "…"), its due date, and a red exclamation mark when other tasks are due the same day.
  Unfinished tasks from every goal and other visible suggestions count (`SessionCoordinator.clashCount(for:)`).
  Tasks are fetched after the inbox, and count once every goal's have loaded.
- Unread suggestions (`read` is null) show in normal colors; read ones are dulled, like in Gmail.
  Opening it marks it as read (`InboxStore.markRead(_:)`); it dulls once the server confirms.
- **Select** (top right) turns on native checkboxes; **Select All / Deselect All** (top left).
  While selecting, the tab bar is replaced by **Dismiss · N Selected · Accept**.
  - **Dismiss** deletes each suggestion on the server; it leaves the list once the server confirms.
  - **Accept** makes each suggestion a task, which shows up in its goal (and in Focus if due today). It leaves the
    list once the server confirms.
- Pressing and holding a message turns on Select mode with that message checked.
- Swiping a message right accepts it (a full swipe is enough); the same swipe also shows **Read** / **Unread**. Swiping left shows **Delete**, which works like
  Dismiss.
- Accept, dismiss and mark-unread failures show an error. Bulk actions apply only to selected matches.
- Tapping a message opens its page (*Suggestion*).
- The tab badge shows how many suggestions are visible.
- **Review** (top left, hidden while selecting) opens the suggestions full screen as a stack of cards with "N left".
  Drag right or ✓ accepts, left or ✕ dismisses, up or ↑ puts it off until the end (this visit only; nothing is saved).
  The card leaves at once and comes back with an error message if the server didn't take it. With none left: "Inbox Zero".

### Suggestion 🧪
Opened by tapping a message in the Inbox. Looks like Add Task, filled in with what's suggested: title, description,
due date (date only) and the goal it's for. Opening it marks it
as read; going back without saving changes nothing else.
- The goal can't be changed: `/inbox/update` doesn't accept `gid`.
- **Same day** lists the tasks, from every goal, and the other visible suggestions (marked "In inbox") due on the chosen date.
- **Save Changes** sends the title, description and due date, and stays on the page; greyed out until something changed.
- If saving, accepting or dismissing fails, the page shows an error.
- **Dismiss** deletes the suggestion and closes the page once the server confirms.
- **Accept** makes it a task with what's on the page, saved or not, and closes the page once the server confirms.

### Review ✅
Needs the backend with `/logs/review`.

A tab, not a feature: its screen and state live in `Features/Contributions` (`ContributionStore`), because it
is about the same completed tasks as the heat map, one week at a time.

Weekly review. Native small centred "Review" title with the week it covers under it
(e.g. December 20 – 26), always showing. Not a large title like Today's: it stayed over the cards on weeks
reached by swiping. Weeks run Sunday to Saturday (`ContributionStore.reviewPeriod`).
Swiping right shows the previous week, left the next; this week is the last.

Each week is one page, and the whole page swipes:
- **Average card**: the daily average as a whole number, with an arrow and the percentage up or down from the
  week before, above the week graph: one bar per day. The graph is always the same height and the busiest day
  fills it, with only that day's count on the left. A dashed line marks the daily average, labelled "avg" on the right.
  The graph's labels stop growing at the largest standard text size, so the day letters stay apart.
- **One day**: tapping a day's column picks it (not days still to come). The other bars turn grey, the date
  under the title becomes that day, the card reads "Tasks completed" with that day's count and no percentage, and
  Goals lists only goals with tasks finished that day ("Nothing finished this day" if none). Tapping the day
  again or beside the graph, changing week or leaving the tab goes back to the week.
- **Goals**: a card per goal with two bars (the shown week and the one before) and "Needs work" when marked.
  A goal with finished tasks also has a dropdown, closed at first: "View 4 tasks" / "Hide tasks".
  It lists each task with its weekday and id.

Rules (`ContributionStore+Review`):
- A task counts on the day it was finished, by the phone's calendar.
- The average is over 7 days, or over the days so far (today included) for this week.
- The percentage compares that average, unrounded, with the week before's over 7 days. Nothing is shown when it
  rounds to 0, the week before had no tasks, or nothing is finished yet this week.
- **Needs work** marks one goal: the one furthest behind its week before at the same rate per day (ties: the
  first). None this week until something is finished.
- Goals keep the server's order. A past week leaves out goals with nothing in either week.
- A deleted goal reads "Deleted goal"; a task finished before the server kept titles reads "Finished task".

A week is fetched when shown (and again each time, when the app comes back with Review open, or by pulling down), and the week before it is fetched ahead.
While it loads there's a spinner. If it can't be fetched: the reason and **Try Again**; a week already on screen
stays there. With no goals: "No goals yet". Signing out forgets the fetched weeks, ignores replies still on the way and returns to this week.

### Profile ✅
Needs the backend with `total` on `/logs/heatmap`, and `/users/photo`.

A tab, not a feature: its screen and account/settings code live in `Features/User`
(`UserStore` for the account, `UserPreferencesStore` for the photo and settings).
Pulling down reloads the goals, the active goals' tasks, contributions and photo.

Top to bottom:
1. **Photo** — a circle; with no photo it shows a person placeholder and a **+** badge. Tapping opens the
   system photo picker; long-press → Remove Photo. Resized to 600 px and kept on the server. A change shows at once;
   if it can't be saved, the previous photo comes back with the reason. Changes are sent one at a time, in order.
   The photo, in a circle, is also the Profile tab's icon (a person symbol without one).
2. **Username** and member-since date, centered under the photo.
3. **Stats** — four tiles, two by two: Goals completed (closed goals), Tasks completed (every finished task),
   Active goals (out of 3, as "2/3") and Ongoing tasks (unfinished tasks of active goals). Worked out from what the
   app already holds: the goals, their tasks, and the all-time count sent with the heat map. Opening the tab only
   fetches tasks a goal is missing. "–" until loaded; a failed fetch keeps the old numbers, and the reason
   shows under the tiles.
4. **Account** — Username → edit screen (optimistic rename, rolled back on failure). Password → new + confirm
   (≥ 8, must match), sent with `PUT /users/update`. Both close once the server accepts.
5. **Settings** — **Daily reminder** switch and, when on, its **Time** (default 9:00 AM). One repeating local
   notification: "Today’s focus" / "Pick one task and finish it." Turning it on asks for permission; it stays off if
   refused, and counts as off if permission is later withdrawn. The app saves nothing: the switch and time are read
   back from what iOS has scheduled. Signing out removes it.
   MCP Connections ⏳ placeholder.
7. **Sign Out** (confirmed).

---

## Rules (configurable, each lives in one place)

| Rule | Value | Where |
|---|---|---|
| Inbox capacity | 10 | `InboxStore.capacity` |
| Active goals at once | 3 | `GoalStore.capacity` |
| Replace Goal title | 5–50 characters with at least one non-whitespace character | `GoalStore` |
| Goal task groups | 7 and 30 days | `TaskStore.soonDays`, `TaskStore.laterDays` |
| Time to undo a completed or deleted task | 5 minutes | `TaskStore.undoTime` |
| Heat map length | 20 weeks (Sunday on top) | `ContributionStore.weeksShown` |
| Goal progress line length | 60 days, counting today | `ContributionStore.goalDaysShown` |
| Daily reminder's default time | 9:00 AM | `UserPreferencesStore.defaultReminderTime` |
| Goals counted as completed | status `closed` | `GoalStore.completedCount` |
| Review weeks to swipe through | 52, counting this one | `ContributionStore.reviewWeeksShown` |
| Review daily average | whole number; this week over the days so far | `ContributionStore+Review` |
| Review percentage | daily average against the week before; hidden at 0 | `ContributionStore+Review` |
| Review "Needs work" | one goal: furthest behind the week before at the same rate | `ContributionStore+Review` |
| "This week" for goal ranking | 7 days | ⏳ not in code yet (belongs on `GoalStore`) |
| Untouched-goal warning | behind pace and 5+ days idle | ⏳ not in code yet (belongs on `GoalStore`) |
| Heat map shades | 0, 1, 2, 3–4, 5+ tasks | `ContributionStore.level(for:)` |
| Username / password | 3–50 / ≥ 8 | `UserRules` (mirrors `Dacite/Users/Models.py`) |
| Profile photo size | longest side 600 px, JPEG | `UserPreferencesStore.photoMaxPixels` |
| A due date counts until | the end of that day, in the phone's time zone | `Date.endOfDay` (`Date+Days`) |
| Due-date wording | "Due today", "2 days overdue"… | `DueDateText` |
| Received-date wording | "9:41 AM", "Yesterday", "Tuesday", "12/18/26" | `ReceivedDateText` |
| Colors | browns #0E0B09 / #1A1411, text #E8E8E8, accent #9AD0DE, red #DA2C38 | `Theme` |

---

## Backend contract

Base URL comes from `Secrets.xcconfig` (`API_BASE_URL`), read by `Config`.

| Endpoint | Method | Body → Response | Used by |
|---|---|---|---|
| `/users/create` | POST | `{username, password}` → `UserAuth` | Sign up |
| `/users/login` | POST | `{username, password}` → `UserAuth` | Sign in |
| `/users/update` | PUT (Bearer) | `{username}` or `{password}` → `UserPublic` | Rename, change password |
| `/users/photo` | GET (Bearer) | → `{photo}` (standard base64 JPEG, or null) | Profile, tab icon |
| `/users/photo` | PUT (Bearer) | `{photo}` (JPEG, at most 1 MB) → `{photo}` | Profile |
| `/users/photo` | DELETE (Bearer) | → `true`, also when there was none | Profile |
| `/logs/heatmap` | GET (Bearer) | `?start_date&end_date&timezone` (IANA name; days are counted in it) → `{start_date, end_date, heatmap: [{date, count}], total}` (`total`: every task ever completed) | Contributions, Profile |
| `/logs/goalmap` | GET (Bearer) | same + `gid` → same + `gid` | Goal |
| `/logs/review` | GET (Bearer) | `?previous_start&start&end` (UTC instants; each period stops short of its end) → `{previous_start, start, end, total, previous_total, goals: [{gid, title, count, previous_count, tasks: [{tid, title, completion_time}]}]}` (`title` can be null) | Review |
| `/goals/create` | POST (Bearer) | `{title, description, deadline, status}` → `GoalPublic` | Add Goal (repo only) |
| `/goals/getall` | GET (Bearer) | → `[GoalPublic]` | Today |
| `/goals/get/{goal_id}` | GET (Bearer) | → `GoalPublic` | repo only |
| `/goals/update` | PUT (Bearer) | `{id, description}` (`null` keeps the description) + any of `title, deadline, status` → `GoalPublic` | Edit, start, finish or replace a goal |
| `/goals/delete/{goal_id}` | DELETE (Bearer) | → `true` | Today |
| `/tasks/get/todays` | GET (Bearer) | `?start&end` (the phone's day, in UTC) → `[Task]` | Today |
| `/tasks/get/forGoal/{gid}` | GET (Bearer) | → `[Task]` | Goal, Add Task |
| `/tasks/create` | POST (Bearer) | `{gid, title, description?, deadline}` → `Task` | repo only |
| `/tasks/update` | PUT (Bearer) | `{id}` + any of `title, description, status, deadline` → `Task` | repo only |
| `/tasks/complete/{task_id}` | POST (Bearer) | `?timezone` → `{date, count: 1}`, the day it was logged under (the task is marked done, and deleted for good after 5 minutes) | Today, Goal |
| `/tasks/undoComplete/{tid}` | PUT (Bearer) | → `Task`, not done or deleted any more (its log, if any, is removed) | Today, Goal |
| `/tasks/delete/{tid}` | DELETE (Bearer) | → `true` | Today, Goal |
| `/inbox/getAll` | GET (Bearer) | → `[MessagePublic]` = `[{id, gid, title, description, deadline, created_at, read}]` | Inbox |
| `/inbox/create` | POST (Bearer) | `{gid, title, description, deadline}` → `MessagePublic` | no screen yet |
| `/inbox/get/{message_id}` | GET (Bearer) | → `MessagePublic` | no screen yet |
| `/inbox/update` | PUT (Bearer) | `{id}` + any of `title, description, deadline, read` → `MessagePublic` | Suggestion |
| `/inbox/accept` | POST (Bearer) | `MessagePublic` → `Task` (made from the values sent; the message is deleted) | Inbox, Suggestion |
| `/inbox/markUnread/{message_id}` | POST (Bearer) | → `null`, once `read` is cleared | Inbox |
| `/inbox/delete/{message_id}` | DELETE (Bearer) | → `true` | Inbox, Suggestion (Dismiss) |

`GoalPublic` includes `completed_tasks`: how many of the goal's tasks have ever been completed, counted from
`task_logs` since finished tasks are purged. Without it the app shows "–".

`Task` includes `removed_at`: when it was completed (`status` is true) or deleted (`status` is false), else null. The
lists still return those tasks until the backend purges them, 5 minutes later. The app uses it to show deleted tasks as deleted.

`UserAuth` = `{username, created_at, updated_at, access_token, refresh_token, token_type}`. Access tokens last
1 hour, refresh tokens 30 days.
`POST /users/get` with the refresh token as Bearer → `UserAuth` with new tokens.

## Errors

The backend sends `{"error": {"code", "message", "details"}}`; FastAPI's own errors send
`{"detail": …}`. Both become `APIError`, and **`ErrorMessages` is the only place that words them**.

| Code (status) | Context | What the user sees |
|---|---|---|
| `user_not_found` (404) | sign in | No account with that username… |
| `unauthorized` (401) | sign in | That password isn't right… |
| `unauthorized` (401) | anywhere else | Your session expired. Sign in again. (signs out) |
| `username_taken`, `unique_violation` (409) | sign up / rename | That username is taken… |
| `validation_error` (422) with `details[]` | any | "Field: reason." from the first bad field |
| `goal_limit_reached` (429) | start a queued goal | You already have the most active goals allowed. Finish one first. |
| `goal_limit_reached` | any other | You already have the most active goals allowed… |
| `value_missing` (400) | any | Something required is missing… |
| FastAPI 422 `detail[]` | any | "Field: reason." from the first bad field |
| `*_create_failed`, `*_delete_failed` (500) | any | Couldn't be saved/deleted. Try again… |
| `database_unavailable` (503) | any | Dacite can't reach its database… |
| 404/405 without a code | any | Feature isn't on the server yet… |
| No connection / timeout | any | You're offline / Can't reach the server… |

Contributions, goals and today's tasks ignore a request cancelled because the user left the screen.

New backend code → add it to `ErrorCode`, then give it words in `ErrorMessages`.

---

## Not done yet
- "Niches completed" on Profile (goals have no category yet).
- MCP Connections screen.
