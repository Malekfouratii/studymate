
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onFavorite;

  const TaskItem({
    super.key,
    required this.task,
    required this.onTap,
    required this.onLongPress,
    required this.onChanged,
    required this.onEdit,
    required this.onFavorite,
  });

  void handleSwipe(BuildContext context, double velocity) {
    if (velocity.abs() < 250) return;

    onChanged(!task.isCompleted);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          task.isCompleted
              ? 'Task marked as not completed'
              : 'Task marked as completed',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        handleSwipe(context, velocity);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            title: Text(task.title),
            subtitle: Text(
              '${task.subject} • ${task.priority}',
            ),
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: onChanged,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: task.isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  onPressed: onFavorite,
                  icon: Icon(
                    task.isFavorite
                        ? Icons.star
                        : Icons.star_border,
                    color: task.isFavorite
                        ? Colors.amber
                        : Colors.grey,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit task',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
