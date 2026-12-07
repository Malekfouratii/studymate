
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  List<Task> tasks = [];
  bool isLoading = true;

  String searchQuery = '';
  String selectedSubject = 'All';
  bool showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // Charger les tâches sauvegardées
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTasks = prefs.getString('saved_tasks');

    debugPrint('LOADED TASKS: $savedTasks');

    if (savedTasks != null) {
      final List<dynamic> decodedTasks = jsonDecode(savedTasks);

      tasks = decodedTasks.map((item) {
        return Task.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } else {
      tasks = [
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

      await saveTasks();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Sauvegarder toutes les tâches
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedTasks = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );

    final success = await prefs.setString(
      'saved_tasks',
      encodedTasks,
    );

    debugPrint('SAVE SUCCESS: $success');
    debugPrint('SAVED TASKS: ${prefs.getString('saved_tasks')}');
  }

  List<String> get subjects {
    final values = tasks
        .map((task) => task.subject)
        .toSet()
        .toList();

    values.sort();

    return ['All', ...values];
  }

  // Recherche et filtres
  List<Task> get filteredTasks {
    return tasks.where((task) {
      final matchesSearch = task.title
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesSubject = selectedSubject == 'All' ||
          task.subject == selectedSubject;

      final matchesFavorite =
          !showFavoritesOnly || task.isFavorite;

      return matchesSearch &&
          matchesSubject &&
          matchesFavorite;
    }).toList();
  }

  // Ajouter une tâche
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

      await saveTasks();
    }
  }

  // Modifier une tâche
  Future<void> editTask(Task task) async {
    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(task: task),
      ),
    );

    if (updatedTask != null) {
      setState(() {
        final index = tasks.indexWhere(
          (item) => item.id == task.id,
        );

        if (index != -1) {
          tasks[index] = updatedTask;
        }
      });

      await saveTasks();
    }
  }

  // Ajouter ou retirer des favoris
  Future<void> toggleFavorite(Task task) async {
    setState(() {
      task.isFavorite = !task.isFavorite;
    });

    await saveTasks();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            task.isFavorite
                ? 'Added to favorites'
                : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  // Ouvrir les détails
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

  // Supprimer une tâche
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
              onPressed: () async {
                setState(() {
                  tasks.remove(task);
                });

                await saveTasks();

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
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
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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
                    initialValue: selectedSubject,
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

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All Tasks'),
                        selected: !showFavoritesOnly,
                        onSelected: (selected) {
                          setState(() {
                            showFavoritesOnly = false;
                          });
                        },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        avatar: const Icon(
                          Icons.star,
                          size: 18,
                        ),
                        label: const Text('Favorites'),
                        selected: showFavoritesOnly,
                        onSelected: (selected) {
                          setState(() {
                            showFavoritesOnly = true;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: displayedTasks.isEmpty
                      ? Center(
                          child: Text(
                            showFavoritesOnly
                                ? 'No favorite tasks yet'
                                : 'No matching tasks found',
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
                              onChanged: (value) async {
                                setState(() {
                                  task.isCompleted =
                                      value ?? false;
                                });

                                await saveTasks();
                              },
                              onEdit: () {
                                editTask(task);
                              },
                              onFavorite: () {
                                toggleFavorite(task);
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
