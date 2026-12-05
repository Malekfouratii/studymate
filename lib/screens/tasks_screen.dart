import 'package:flutter/material.dart';
import '../widgets/task_item.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';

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
      description: 'Complete the Flutter exercises',
      subject: 'Mobile Development',
      dueDate: DateTime(2026, 12, 10),
      priority: 'High',
    ),
    Task(
      id: '2',
      title: 'Database Project',
      description: 'Prepare the database project',
      subject: 'Database',
      dueDate: DateTime(2026, 12, 12),
      priority: 'Medium',
    ),
    Task(
      id: '3',
      title: 'Marketing Revision',
      description: 'Revise the marketing lessons',
      subject: 'Marketing',
      dueDate: DateTime(2026, 12, 15),
      priority: 'Low',
    ),
  ];

  String searchQuery = '';
  String selectedSubject = 'All';

  List<String> get subjects {
    final values = tasks
        .map((task) => task.subject)
        .toSet()
        .toList();

    values.sort();

    return ['All', ...values];
  }

  List<Task> get filteredTasks {
    return tasks.where((task) {
      final matchesSearch = task.title
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesSubject = selectedSubject == 'All' ||
          task.subject == selectedSubject;

      return matchesSearch && matchesSubject;
    }).toList();
  }

  Future<void> openAddTaskScreen() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    if (newTask != null) {
      setState(() {
        tasks.add(newTask);
      });
    }
  }

  void openTaskDetails(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(
          task: task,
        ),
      ),
    );
  }

  void deleteTask(Task task) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task'),
          content: Text(
            'Do you want to delete "${task.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  tasks.remove(task);
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedTasks = filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Text('No tasks yet'),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search tasks...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedSubject,
                    decoration: const InputDecoration(
                      labelText: 'Filter by subject',
                      border: OutlineInputBorder(),
                    ),
                    items: subjects.map((subject) {
                      return DropdownMenuItem<String>(
                        value: subject,
                        child: Text(subject),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSubject = value ?? 'All';
                      });
                    },
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: displayedTasks.isEmpty
                      ? const Center(
                          child: Text(
                            'No matching tasks found',
                          ),
                        )
                      : ListView.builder(
                          itemCount: displayedTasks.length,
                          itemBuilder: (context, index) {
                            final task = displayedTasks[index];

                            return TaskItem(
                              task: task,
                              onTap: () {
                                openTaskDetails(task);
                              },
                              onLongPress: () {
                                deleteTask(task);
                              },
                              onChanged: (value) {
                                setState(() {
                                  task.isCompleted = value ?? false;
                                });
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddTaskScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}