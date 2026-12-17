# Project rules

Clean Architecture, split by feature, with BLoC for state. Rules marked
**(tested)** are enforced by `test/architecture_test.dart`.

## Layers

```
lib/
  app/                composition: dependency injection, app shell, home page
  core/               shared by every feature: widgets, theme, failures
  features/<name>/
    domain/           entities, repository interfaces, use cases
    data/             data sources, row mapping, repository implementations
    presentation/     blocs, pages, widgets
```

1. Dependencies point inwards: presentation → domain ← data. **(tested)**
2. `domain` is plain Dart: no Flutter, no database, no other layer. **(tested)**
3. `presentation` never imports `data`. **(tested)**
4. A feature may import another feature's `domain` and nothing else of it.
   Screens that combine features live in `app/`. **(tested)**
5. `core` never imports a feature or `app`. **(tested)**
6. `get_it` is used only in `app/`. Everything else takes its dependencies
   through the constructor. **(tested)**

## Domain and data

7. One use case per user action or business operation, as a callable class.
8. State changes on an entity are methods on that entity (`markFailed`), not
   field edits made elsewhere.
9. Repositories turn plugin exceptions into a `Failure`. Nothing above `data`
   catches a database exception.
10. The local database is the source of truth. Write locally first; the network
    never blocks the user.
11. Time comes from an injected `Clock`, so tests control it.

## State

12. Use a `Bloc` when there are distinct events or ordering matters, and a
    `Cubit` for a simple value. No `setState` for app or form state.
13. States and events are immutable and `Equatable`. Screen states are sealed
    classes, so the compiler checks that every one is handled.
14. Every screen that loads data handles loading, empty, error with retry, and
    success.
15. Choose each event's concurrency on purpose (`sequential`, `droppable`,
    `restartable`) when the handler awaits.
16. Blocs do not know about each other. They share a repository stream, or a
    page in `app/` connects them.

## Widgets

17. One public widget per file. No `_buildSomething()` methods; make a widget.
18. A widget with no feature knowledge goes in `core/widgets`. One that knows
    an entity stays in its feature.
19. Reusable widgets take values and callbacks. Only pages and feature widgets
    read a bloc.
20. Colours come from the theme and spacing from `AppSpacing`.

## Tests

21. Use cases and repositories are tested against a real SQLite database; blocs
    with `bloc_test`; screens with mocked blocs.
22. A bug fix starts with a failing test.
