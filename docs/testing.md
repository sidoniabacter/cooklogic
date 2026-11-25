# Testing

How to check that something works. Read this before saying that it does.

## The quick check

```
flutter analyze
flutter test
```

`flutter analyze` must report no issues. `flutter test` runs the widget tests
in `test/`: app launch and routes (`widget_test.dart`) and the start page
structure (`start_page_test.dart`).

## Rules

- "Done" is said only after both commands are green and the behaviour was
  tried by hand in the running app.
- A failing test is reported, not removed or rewritten to pass.
- Do not claim behavior was verified by hand unless it was actually tried in
  the app.
