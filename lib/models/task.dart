
class Task {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final String priority;
  bool isCompleted;
  final String resourceUrl;
  bool isFavorite;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
    this.resourceUrl = '',
    this.isFavorite = false,
  });

  // Convertir une tâche en JSON pour la sauvegarder
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted,
      'resourceUrl': resourceUrl,
      'isFavorite': isFavorite,
    };
  }

  // Recréer une tâche à partir des données sauvegardées
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      subject: json['subject'],
      dueDate: DateTime.parse(json['dueDate']),
      priority: json['priority'],
      isCompleted: json['isCompleted'] ?? false,
      resourceUrl: json['resourceUrl'] ?? '',
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}
