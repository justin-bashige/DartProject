import 'dart:io';

import '../lib/src/file_repository.dart';
import '../lib/src/task.dart';
import '../lib/src/task_manager.dart';

const defaultDataFile = 'tasks.json';

void main(List<String> args) async {
  final repo = FileRepository<Task>(
    file: File(defaultDataFile),
    serializer: (task) => task.toJson(),
    deserializer: (json) => Task.fromJson(json),
  );
  final manager = TaskManager(repository: repo);

  await manager.init();

  if (args.isEmpty) {
    await _runInteractiveMode(manager);
    return;
  }

  final command = args[0];

  try {
    switch (command) {
      case 'add':
        await _handleAdd(manager, args);
        break;
      case 'list':
        await _handleList(manager, args);
        break;
      case 'done':
        await _handleDone(manager, args);
        break;
      case 'delete':
        await _handleDelete(manager, args);
        break;
      default:
        stderr.writeln('Unknown command: $command');
        _printUsage();
        break;
    }
  } catch (e) {
    stderr.writeln('Error: $e');
  }
}

void _printUsage() {
  print('''
Usage:
  dart run bin/main.dart add <title> <priority> [deadline YYYY-MM-DD]
  dart run bin/main.dart list [priority|date]
  dart run bin/main.dart done <id>
  dart run bin/main.dart delete <id>

Priorities: low, medium, high
''');
}

Future<void> _handleAdd(TaskManager manager, List<String> args) async {
  if (args.length < 3) {
    throw ArgumentError('add requires title and priority.');
  }

  final title = args[1];
  final priority = _parsePriority(args[2]);
  DateTime? deadline;
  if (args.length >= 4) {
    deadline = DateTime.parse(args[3]);
  }

  await manager.addTask(title, priority, deadline: deadline);
  print('Task added successfully.');
}

Future<void> _handleList(TaskManager manager, List<String> args) async {
  final sortBy = args.length >= 2 ? args[1] : 'priority';
  final tasks = await manager.listTasks(sortBy: sortBy);
  if (tasks.isEmpty) {
    print('No tasks found.');
    return;
  }
  for (final task in tasks) {
    print(task.display());
  }
}

Future<void> _handleDone(TaskManager manager, List<String> args) async {
  if (args.length != 2) {
    throw ArgumentError('done requires task id.');
  }
  await manager.markDone(args[1]);
  print('Task marked as done.');
}

Future<void> _handleDelete(TaskManager manager, List<String> args) async {
  if (args.length != 2) {
    throw ArgumentError('delete requires task id.');
  }
  await manager.deleteTask(args[1]);
  print('Task deleted.');
}

Future<void> _runInteractiveMode(TaskManager manager) async {
  print('Interactive Task Manager');
  print('Type a command, or help to show options.');

  while (true) {
    stdout.write('> ');
    final input = stdin.readLineSync();
    if (input == null) {
      print('Goodbye.');
      return;
    }

    final parts = input.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) {
      continue;
    }

    final command = parts[0].toLowerCase();

    try {
      switch (command) {
        case 'add':
          await _interactiveAdd(manager);
          break;
        case 'list':
          await _handleList(manager, parts);
          break;
        case 'done':
          if (parts.length != 2) {
            print('Usage: done <id>');
            break;
          }
          await manager.markDone(parts[1]);
          print('Task marked as done.');
          break;
        case 'delete':
          if (parts.length != 2) {
            print('Usage: delete <id>');
            break;
          }
          await manager.deleteTask(parts[1]);
          print('Task deleted.');
          break;
        case 'help':
          _printUsage();
          break;
        case 'exit':
        case 'quit':
          print('Goodbye.');
          return;
        default:
          print('Unknown command: $command');
          _printUsage();
          break;
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}

Future<void> _interactiveAdd(TaskManager manager) async {
  stdout.write('Title: ');
  final title = stdin.readLineSync()?.trim() ?? '';
  if (title.isEmpty) {
    print('Title cannot be empty.');
    return;
  }

  stdout.write('Priority (low, medium, high): ');
  final priorityInput = stdin.readLineSync()?.trim() ?? '';
  late final Priority priority;
  try {
    priority = _parsePriority(priorityInput);
  } catch (e) {
    print('Invalid priority.');
    return;
  }

  stdout.write('Deadline (YYYY-MM-DD, optional): ');
  final deadlineInput = stdin.readLineSync()?.trim();
  DateTime? deadline;
  if (deadlineInput != null && deadlineInput.isNotEmpty) {
    try {
      deadline = DateTime.parse(deadlineInput);
    } catch (_) {
      print('Invalid date format. Use YYYY-MM-DD.');
      return;
    }
  }

  await manager.addTask(title, priority, deadline: deadline);
  print('Task added successfully.');
}

Priority _parsePriority(String input) {
  switch (input.toLowerCase()) {
    case 'low':
      return Priority.low;
    case 'medium':
      return Priority.medium;
    case 'high':
      return Priority.high;
    default:
      throw ArgumentError('Priority must be low, medium, or high.');
  }
}
