enum Priority { low, medium, high }

abstract class Task {
  final String id;
  final String title;
  final Priority priority;
  DateTime? deadline;
  bool done;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.done = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final priority = Priority.values.firstWhere(
      (element) => element.name == json['priority'],
      orElse: () => Priority.low,
    );

    if (json['type'] == 'urgent') {
      return UrgentTask(
        id: json['id'],
        title: json['title'],
        priority: priority,
        deadline: json['deadline'] == null
            ? null
            : DateTime.parse(json['deadline']),
        done: json['done'] ?? false,
      );
    }

    return NormalTask(
      id: json['id'],
      title: json['title'],
      priority: priority,
      deadline: json['deadline'] == null
          ? null
          : DateTime.parse(json['deadline']),
      done: json['done'] ?? false,
    );
  }

  Map<String, dynamic> toJson();

  String display();
}

class NormalTask extends Task {
  NormalTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.done,
  });

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'priority': priority.name,
    'deadline': deadline?.toIso8601String(),
    'done': done,
    'type': 'normal',
  };

  @override
  String display() {
    final status = done ? '✅' : '⬜';
    final deadlineText = deadline != null
        ? ' | due ${deadline!.toIso8601String().split('T').first}'
        : '';
    return '$status [$id] $title (${priority.name})$deadlineText';
  }
}

class UrgentTask extends Task {
  UrgentTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.done,
  }) : assert(priority == Priority.high, 'UrgentTask must use high priority.');

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'priority': priority.name,
    'deadline': deadline?.toIso8601String(),
    'done': done,
    'type': 'urgent',
  };

  @override
  String display() {
    final status = done ? '✅' : '🚨';
    final deadlineText = deadline != null
        ? ' | due ${deadline!.toIso8601String().split('T').first}'
        : '';
    return '$status [$id] $title (${priority.name.toUpperCase()})$deadlineText';
  }
}
