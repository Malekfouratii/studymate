
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;

  const TaskDetailsScreen({
    super.key,
    required this.task,
  });

  Future<void> openResource(BuildContext context) async {
    // Vérifier si le lien existe.
    if (task.resourceUrl.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No resource link available.'),
        ),
      );
      return;
    }

    // Vérifier si le lien est valide.
    final Uri? url = Uri.tryParse(task.resourceUrl.trim());

    if (url == null ||
        !(url.scheme == 'https' || url.scheme == 'http') ||
        url.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid resource link.'),
        ),
      );
      return;
    }

    // Navigateur sélectionné par défaut.
    String selectedBrowser = 'com.android.chrome';

    // Afficher la fenêtre de sélection.
    final String? browser = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget browserOption(
              String name,
              String packageName,
              IconData icon,
            ) {
              final bool selected =
                  selectedBrowser == packageName;

              return ListTile(
                leading: Icon(icon, size: 30),
                title: Text(name),
                trailing: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                ),
                onTap: () {
                  setDialogState(() {
                    selectedBrowser = packageName;
                  });
                },
              );
            }

            return AlertDialog(
              title: const Text('Choose a browser'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  browserOption(
                    'Google Chrome',
                    'com.android.chrome',
                    Icons.language,
                  ),
                  browserOption(
                    'Microsoft Edge',
                    'com.microsoft.emmx',
                    Icons.public,
                  ),
                  browserOption(
                    'Mozilla Firefox',
                    'org.mozilla.firefox',
                    Icons.travel_explore,
                  ),
                ],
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
                    Navigator.pop(
                      dialogContext,
                      selectedBrowser,
                    );
                  },
                  child: const Text('Open'),
                ),
              ],
            );
          },
        );
      },
    );

    // Vérifier que l'écran existe toujours après la boîte de dialogue.
    if (!context.mounted) return;

    // Si l'utilisateur annule.
    if (browser == null) return;

    // Ouvrir le navigateur choisi.
    try {
      if (Theme.of(context).platform == TargetPlatform.android) {
        await const MethodChannel('studymate/browser')
            .invokeMethod(
          'openInBrowser',
          {
            'url': url.toString(),
            'package': browser,
          },
        );
      } else {
        final bool launched = await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );

        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to open this resource.'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to open the selected browser.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(task.description),

            const SizedBox(height: 20),

            const Text(
              'Subject',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(task.subject),

            const SizedBox(height: 20),

            const Text(
              'Due date',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
            ),

            const SizedBox(height: 20),

            const Text(
              'Priority',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(task.priority),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  task.isCompleted ? 'Completed' : 'Pending',
                ),
              ],
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => openResource(context),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Resource'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
