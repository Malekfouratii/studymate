
class Task {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final String priority;
  bool isCompleted;
  final String resourceUrl;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
    this.resourceUrl = '',
  });
}
