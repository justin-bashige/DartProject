import 'file_repository.dart';
import 'task.dart';

abstract class TaskManagerInterface {
  Future<void> addTask(String title, Priority priority, {DateTime? deadline});
  Future<List<Task>> listTasks({String sortBy});
  Future<void> markDone(String id);
  Future<void> deleteTask(String id);
}

class TaskManager implements TaskManagerInterface {
  final FileRepository<Task> repository;
  final List<Task> _tasks = [];

  TaskManager({required this.repository});

  Future<void> init() async {
    _tasks.clear();
    _tasks.addAll(await repository.loadAll());
  }

  @override
  Future<void> addTask(
    String title,
    Priority priority, {
    DateTime? deadline,
  }) async {
    if (title.trim().isEmpty) {
      throw TaskValidationException('Task title cannot be empty.');
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final task = priority == Priority.high
        ? UrgentTask(
            id: id,
            title: title,
            priority: priority,
            deadline: deadline,
          )
        : NormalTask(
            id: id,
            title: title,
            priority: priority,
            deadline: deadline,
          );

    _tasks.add(task);
    await repository.saveAll(_tasks);
  }

  @override
  Future<List<Task>> listTasks({String sortBy = 'priority'}) async {
    final copied = List<Task>.from(_tasks);
    if (sortBy == 'date') {
      copied.sort((a, b) {
        if (a.deadline == null && b.deadline == null) return 0;
        if (a.deadline == null) return 1;
        if (b.deadline == null) return -1;
        return a.deadline!.compareTo(b.deadline!);
      });
    } else {
      copied.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    return copied;
  }

  @override
  Future<void> markDone(String id) async {
    final task = _tasks.firstWhere(
      (task) => task.id == id,
      orElse: () => throw TaskNotFoundException('Task with id $id not found.'),
    );
    task.done = true;
    await repository.saveAll(_tasks);
  }

  @override
  Future<void> deleteTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw TaskNotFoundException('Task with id $id not found.');
    }
    _tasks.removeAt(index);
    await repository.saveAll(_tasks);
  }
}

class TaskException implements Exception {
  final String message;
  TaskException(this.message);

  @override
  String toString() => 'TaskException: $message';
}

class TaskNotFoundException extends TaskException {
  TaskNotFoundException(String message) : super(message);
}

class TaskValidationException extends TaskException {
  TaskValidationException(String message) : super(message);
}
