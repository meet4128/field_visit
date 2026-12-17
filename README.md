# Field Visits

A small Flutter app for a field agent: log a shop visit, see today's visits,
and trust that nothing is lost when the signal drops.

## Run it

You need Flutter (built and tested with 3.44.7) and an open simulator,
emulator or phone.

```bash
flutter run
```

There is no server to start: the endpoint is a stub inside the app. Run the
tests with `flutter test`.

## Try losing the signal

1. Turn **Simulated signal** off and log a visit. It appears straight away,
   then shows "No signal, will retry".
2. Close the app fully and open it again. The visit is still there.
3. The switch is back on after a restart, so the visit syncs. Without a
   restart, turning the switch on does the same.

## How it works

Clean Architecture, split by feature, with BLoC for state. The rules are in
[ARCHITECTURE.md](ARCHITECTURE.md), and `test/architecture_test.dart` fails if an
import breaks the layering.

| Where | What |
| --- | --- |
| `lib/app/` | Dependency injection, and the home page that joins the features |
| `lib/core/` | Reusable widgets, theme, failures |
| `lib/features/visits/` | Logging visits, storing them in SQLite, today's list |
| `lib/features/sync/` | Uploads, backoff and retry, and the stub endpoint |
| `lib/features/signal/` | Whether there is signal, and the switch to lose it |

Good places to start reading: `sync/domain/usecases/sync_visits.dart` (what to
send) and `sync/presentation/bloc/sync_bloc.dart` (when to send it).

- **Saved first, synced second.** The form closes only after the visit is in
  SQLite. No network call is involved in saving.
- **The queue is the table.** A visit needs syncing if `synced_at` is null.
  There is no second queue to drift out of step.
- **Retries** wait 2s, 4s, 8s and so on, up to 5 minutes, and never give up.
  Opening the app, returning to it, the signal coming back, or tapping
  "Sync now" tries at once.
- **No duplicates.** Each visit's id is made on the phone. If the server saves a
  visit but the reply is lost, the retry sends the same id. This relies on the
  real server ignoring ids it already has.
- **Earlier visits** that have not synced are not in today's list, but they still
  upload, and the main screen counts them.

## What was checked

- 31 tests: retry and backoff, timeouts, a lost reply, a visit saved during a
  sync, the signal returning, reopening the database, the day boundary, every
  screen state, the form, and the architecture rules.
- By hand on an iPhone 17 simulator (iOS 26.4): a visit logged with the signal
  off, the app killed while it was unsynced, then reopened. The visit was still
  in the database and synced on launch.
- Not checked: Android, and a physical phone.

Built with Claude Code.

## Limits

- Sync runs only while the app is running, not in the background.
- The stub accepts everything and stores nothing.
- Signal changes come from the switch, not the phone. The sync code already
  reacts to them; a real `SignalRepository` would plug in behind the interface.

## One thing I'd change

Every failure is treated as temporary. If a real server rejected a visit as
invalid, the app would retry it forever. I'd separate "try again later" from
"this needs fixing", and let the agent correct the visit.

## What I'd do next

1. Background sync, so visits upload with the app closed.
2. A `SignalRepository` that reads the phone's real connectivity.
3. Keep a half-filled form if the app is closed.
4. A shop front photo, uploaded separately so it can't hold up the visit.
