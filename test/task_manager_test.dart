import 'dart:io';

import 'package:test/test.dart';
import '../lib/src/file_repository.dart';
import '../lib/src/task.dart';
import '../lib/src/task_manager.dart';

void main() {
  late Directory tempDir;
  late File dataFile;
  late TaskManager manager;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('task_manager_test');
    dataFile = File('${tempDir.path}/tasks.json');
    final repo = FileRepository<Task>(
      file: dataFile,
      serializer: (task) => task.toJson(),
      deserializer: (json) => Task.fromJson(json),
    );
    manager = TaskManager(repository: repo);
    await manager.init();
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('adds a task and persists it', () async {
    await manager.addTask('Test task', Priority.medium);
    final tasks = await manager.listTasks();
    expect(tasks, hasLength(1));
    expect(tasks.first.title, 'Test task');
    expect(tasks.first.priority, Priority.medium);
    expect(await dataFile.exists(), isTrue);
  });

  test('marks a task done', () async {
    await manager.addTask('Done task', Priority.low);
    final tasks = await manager.listTasks();
    final id = tasks.first.id;
    await manager.markDone(id);
    final updated = await manager.listTasks();
    expect(updated.first.done, isTrue);
  });

  test('deletes a task', () async {
    await manager.addTask('Delete task', Priority.high);
    final tasks = await manager.listTasks();
    final id = tasks.first.id;
    await manager.deleteTask(id);
    final after = await manager.listTasks();
    expect(after, isEmpty);
  });

  test('throws when marking unknown task done', () async {
    expect(
      () async => manager.markDone('missing-id'),
      throwsA(isA<TaskNotFoundException>()),
    );
  });

  test('sorts by date correctly', () async {
    await manager.addTask(
      'First task',
      Priority.low,
      deadline: DateTime(2026, 1, 1),
    );
    await manager.addTask(
      'Second task',
      Priority.medium,
      deadline: DateTime(2025, 1, 1),
    );
    final tasks = await manager.listTasks(sortBy: 'date');
    expect(tasks.map((t) => t.title).toList(), ['Second task', 'First task']);
  });
}
