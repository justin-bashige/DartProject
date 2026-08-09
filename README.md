# Task Manager CLI

A simple command-line task management app written in Dart.

## Features

- Add a task with title, priority, and optional deadline.
- List tasks sorted by priority or deadline.
- Mark tasks as done.
- Delete tasks.
- Persist data in a local JSON file.

## Run

1. Install dependencies:

```bash
dart pub get
```

2. Run the app:

```bash
dart run bin/main.dart add "Pay bills" high 2026-08-15

dart run bin/main.dart list priority

dart run bin/main.dart done <task-id>

dart run bin/main.dart delete <task-id>
```

Tasks are stored in `tasks.json` next to the app.

## Tests

Run:

```bash
dart test
```
