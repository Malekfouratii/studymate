
import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({
    super.key,
    this.task,
  });

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final subjectController = TextEditingController();
  final resourceUrlController = TextEditingController();

  DateTime? selectedDate;
  String priority = 'Medium';

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    if (task != null) {
      titleController.text = task.title;
      descriptionController.text = task.description;
      subjectController.text = task.subject;
      resourceUrlController.text = task.resourceUrl;
      selectedDate = task.dueDate;
      priority = task.priority;
    }
  }

  Future<void> chooseDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void saveTask() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a due date'),
        ),
      );
      return;
    }

    final oldTask = widget.task;

    final updatedTask = Task(
      id: oldTask?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      subject: subjectController.text.trim(),
      dueDate: selectedDate!,
      priority: priority,
      resourceUrl: resourceUrlController.text.trim(),
      isCompleted: oldTask?.isCompleted ?? false,
      isFavorite: oldTask?.isFavorite ?? false,
    );

    Navigator.pop(context, updatedTask);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    subjectController.dispose();
    resourceUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Task' : 'Add a new task',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task title',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Enter task title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter task description',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Subject',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: subjectController,
                decoration: const InputDecoration(
                  hintText: 'Enter subject name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Resource URL (optional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: resourceUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'https://example.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
                validator: (value) {
                  final url = value?.trim() ?? '';

                  if (url.isEmpty) return null;

                  final uri = Uri.tryParse(url);

                  if (uri == null ||
                      !(uri.scheme == 'https' || uri.scheme == 'http') ||
                      uri.host.isEmpty) {
                    return 'Please enter a valid URL (https://...)';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Due date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: chooseDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  selectedDate == null
                      ? 'Choose due date'
                      : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Priority',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              RadioListTile<String>(
                title: const Text('Low'),
                value: 'Low',
                groupValue: priority,
                onChanged: (value) {
                  setState(() {
                    priority = value!;
                  });
                },
              ),
              RadioListTile<String>(
                title: const Text('Medium'),
                value: 'Medium',
                groupValue: priority,
                onChanged: (value) {
                  setState(() {
                    priority = value!;
                  });
                },
              ),
              RadioListTile<String>(
                title: const Text('High'),
                value: 'High',
                groupValue: priority,
                onChanged: (value) {
                  setState(() {
                    priority = value!;
                  });
                },
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveTask,
                  child: Text(
                    isEditing ? 'Save Changes' : 'Save Task',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
