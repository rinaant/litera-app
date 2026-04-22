// ─── User ─────────────────────────────────────────────────────────────────────
class UserModel {
  final String id, name, email;
  final String? avatar, createdAt;

  UserModel({required this.id, required this.name, required this.email, this.avatar, this.createdAt});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        avatar: j['avatar'],
        createdAt: j['created_at'],
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'avatar': avatar};

  String get initials => name.split(' ').take(2).map((w) => w.isEmpty ? '' : w[0]).join().toUpperCase();
  String get firstName => name.split(' ').first;
}

// ─── Task ─────────────────────────────────────────────────────────────────────
class TaskModel {
  final String id, title, description, priority, status;
  final String? dueDate, projectId, createdAt;
  final List<String> tags;

  TaskModel({
    required this.id, required this.title, required this.description,
    required this.priority, required this.status,
    this.dueDate, this.projectId, this.createdAt, required this.tags,
  });

  factory TaskModel.fromJson(Map<String, dynamic> j) {
    List<String> parseTags(dynamic t) {
      if (t == null) return [];
      if (t is List) return t.map((e) => e.toString()).toList();
      return [];
    }

    String? parseDate(dynamic v) {
      if (v == null || v == '') return null;
      return v.toString().split('T')[0];
    }

    return TaskModel(
      id: j['id'] ?? '',
      title: j['title'] ?? '',
      description: j['description'] ?? '',
      priority: j['priority'] ?? 'medium',
      status: j['status'] ?? 'todo',
      dueDate: parseDate(j['dueDate'] ?? j['due_date']),
      projectId: j['projectId'] ?? j['project_id'],
      tags: parseTags(j['tags']),
      createdAt: j['createdAt'] ?? j['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title, 'description': description, 'priority': priority,
        'status': status, 'dueDate': dueDate, 'projectId': projectId, 'tags': tags,
      };

  bool get isOverdue {
    if (dueDate == null || status == 'completed') return false;
    return DateTime.tryParse(dueDate!)?.isBefore(DateTime.now()) ?? false;
  }
}

class TaskStats {
  final int total, todo, inProgress, completed, urgent;

  TaskStats({required this.total, required this.todo, required this.inProgress, required this.completed, required this.urgent});

  factory TaskStats.fromJson(Map<String, dynamic> j) => TaskStats(
        total: j['total'] ?? 0,
        todo: j['todo'] ?? 0,
        inProgress: j['in_progress'] ?? 0,
        completed: j['completed'] ?? 0,
        urgent: j['urgent'] ?? 0,
      );

  factory TaskStats.empty() => TaskStats(total: 0, todo: 0, inProgress: 0, completed: 0, urgent: 0);
}

// ─── Project ──────────────────────────────────────────────────────────────────
class ProjectModel {
  final String id, name, description, status, color;
  final String? deadline, createdAt;
  final int taskCount, completedCount, progress;

  ProjectModel({
    required this.id, required this.name, required this.description,
    required this.status, required this.color,
    this.deadline, this.createdAt,
    required this.taskCount, required this.completedCount, required this.progress,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> j) => ProjectModel(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        description: j['description'] ?? '',
        status: j['status'] ?? 'planning',
        color: j['color'] ?? '#6B9071',
        deadline: j['deadline'],
        taskCount: j['taskCount'] ?? 0,
        completedCount: j['completedCount'] ?? 0,
        progress: j['progress'] ?? 0,
        createdAt: j['createdAt'] ?? j['created_at'],
      );

  Map<String, dynamic> toJson() => {
        'name': name, 'description': description, 'status': status,
        'color': color, 'deadline': deadline,
      };
}
