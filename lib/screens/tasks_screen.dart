
import 'package:flutter/material.dart';
import '../models/task.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {

  final List<Task> tasks = [
    Task(
      id: '1',
      title: 'Flutter Assignment',
      description: 'Complete the Flutter practical exercises.',
      subject: 'Mobile Development',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: 'High',
    ),
    Task(
      id: '2',
      title: 'Database Project',
      description: 'Prepare the database project report.',
      subject: 'Database',
      dueDate: DateTime.now().add(const Duration(days: 4)),
      priority: 'Medium',
    ),
    Task(
      id: '3',
      title: 'English Presentation',
      description: 'Prepare the oral presentation.',
      subject: 'English',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      priority: 'Low',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,

        itemBuilder: (context, index) {
          final task = tasks[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),

            child: CheckboxListTile(
              value: task.isCompleted,

              onChanged: (value) {
                setState(() {
                  task.isCompleted = value ?? false;
                });
              },

              title: Text(
                task.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),

              subtitle: Text(
                '${task.subject} • ${task.priority} priority',
              ),

              secondary: const Icon(
                Icons.assignment,
                color: Color(0xFF3949AB),
              ),
            ),
          );
        },
      ),
    );
  }
}
