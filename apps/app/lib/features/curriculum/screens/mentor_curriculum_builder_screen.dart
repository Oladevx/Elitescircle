import 'package:flutter/material.dart';

/// Mentor Curriculum Builder Screen (Loop 18)
/// Allows mentors to build, organize, and drag-reorder modules and lessons with drip scheduling.
class MentorCurriculumBuilderScreen extends StatefulWidget {
  const MentorCurriculumBuilderScreen({super.key});

  @override
  State<MentorCurriculumBuilderScreen> createState() => _MentorCurriculumBuilderScreenState();
}

class _MentorCurriculumBuilderScreenState extends State<MentorCurriculumBuilderScreen> {
  final List<Map<String, dynamic>> _modules = [
    {
      'id': 'm1',
      'title': 'Module 1: Foundations of Kingdom Mentorship',
      'description': 'Core principles, biblical alignment, and setting expectations.',
      'orderIndex': 0,
      'isArchived': false,
      'lessons': [
        {
          'id': 'l1',
          'title': 'Lesson 1.1: Biblical Foundations & Calling',
          'contentType': 'video',
          'durationSeconds': 1200,
          'dripAvailableAt': null,
          'orderIndex': 0,
        },
        {
          'id': 'l2',
          'title': 'Lesson 1.2: Mentor-Mentee Covenant PDF',
          'contentType': 'pdf',
          'durationSeconds': 0,
          'dripAvailableAt': '2026-08-01',
          'orderIndex': 1,
        },
      ],
    },
    {
      'id': 'm2',
      'title': 'Module 2: Advanced Discipleship & Growth',
      'description': 'Practical frameworks for 1-on-1 spiritual formation.',
      'orderIndex': 1,
      'isArchived': false,
      'lessons': [
        {
          'id': 'l3',
          'title': 'Lesson 2.1: Spiritual Formation Audio Session',
          'contentType': 'audio',
          'durationSeconds': 1800,
          'dripAvailableAt': '2026-08-07',
          'orderIndex': 0,
        },
      ],
    },
  ];

  void _showAddModuleDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Module'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Module Title (e.g. Week 1: Foundations)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty) return;
              setState(() {
                _modules.add({
                  'id': 'm_${DateTime.now().millisecondsSinceEpoch}',
                  'title': titleController.text.trim(),
                  'description': descController.text.trim(),
                  'orderIndex': _modules.length,
                  'isArchived': false,
                  'lessons': <Map<String, dynamic>>[],
                });
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Module created!'), backgroundColor: Colors.green),
              );
            },
            child: const Text('Create Module'),
          ),
        ],
      ),
    );
  }

  void _showAddLessonDialog(Map<String, dynamic> module) {
    final titleController = TextEditingController();
    var contentType = 'video';

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Lesson to ${module['title']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Lesson Title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: contentType,
              decoration: const InputDecoration(labelText: 'Content Type'),
              items: const [
                DropdownMenuItem(value: 'video', child: Text('Video Session')),
                DropdownMenuItem(value: 'audio', child: Text('Audio Recording')),
                DropdownMenuItem(value: 'pdf', child: Text('PDF Resource')),
                DropdownMenuItem(value: 'slides', child: Text('Presentation Slides')),
                DropdownMenuItem(value: 'quiz', child: Text('Interactive Quiz')),
                DropdownMenuItem(value: 'assignment', child: Text('Practical Assignment')),
              ],
              onChanged: (val) {
                if (val != null) contentType = val;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty) return;
              final lessons = module['lessons'] as List<Map<String, dynamic>>;
              setState(() {
                lessons.add({
                  'id': 'l_${DateTime.now().millisecondsSinceEpoch}',
                  'title': titleController.text.trim(),
                  'contentType': contentType,
                  'durationSeconds': 600,
                  'dripAvailableAt': null,
                  'orderIndex': lessons.length,
                });
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Lesson added!'), backgroundColor: Colors.green),
              );
            },
            child: const Text('Add Lesson'),
          ),
        ],
      ),
    );
  }

  void _deleteModule(int index) {
    final module = _modules[index];
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete or Archive Module?'),
        content: const Text(
          'If students have already recorded progress in this module, it will be soft-archived to preserve student certificates and progress logs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              setState(() {
                module['isArchived'] = true;
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Module soft-archived.')),
              );
            },
            child: const Text('Archive Module'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              setState(() {
                _modules.removeAt(index);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Module deleted.')),
              );
            },
            child: const Text('Delete Module'),
          ),
        ],
      ),
    );
  }

  IconData _getContentIcon(String contentType) {
    switch (contentType) {
      case 'video':
        return Icons.play_circle_fill_rounded;
      case 'audio':
        return Icons.audiotrack_rounded;
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'slides':
        return Icons.slideshow_rounded;
      case 'quiz':
        return Icons.quiz_rounded;
      case 'assignment':
        return Icons.assignment_turned_in_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Curriculum Builder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _showAddModuleDialog,
            tooltip: 'Add Module',
          ),
        ],
      ),
      body: _modules.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book_rounded, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('No modules created yet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _showAddModuleDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create First Module'),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _modules.length,
              // ignore: deprecated_member_use
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _modules.removeAt(oldIndex);
                  _modules.insert(newIndex, item);
                  for (int i = 0; i < _modules.length; i++) {
                    _modules[i]['orderIndex'] = i;
                  }
                });
              },
              itemBuilder: (context, index) {
                final module = _modules[index];
                final lessons = module['lessons'] as List<Map<String, dynamic>>;

                return Card(
                  key: ValueKey(module['id']),
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: ExpansionTile(
                    key: ValueKey('tile_${module['id']}'),
                    leading: const Icon(Icons.drag_indicator_rounded),
                    title: Text(
                      module['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${lessons.length} lessons • ${module['description'] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                          onPressed: () => _showAddLessonDialog(module),
                          tooltip: 'Add Lesson',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                          onPressed: () => _deleteModule(index),
                          tooltip: 'Delete Module',
                        ),
                      ],
                    ),
                    children: [
                      if (lessons.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No lessons in this module yet. Click + to add one.', style: TextStyle(color: Colors.grey)),
                        )
                      else
                        ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: lessons.length,
                          // ignore: deprecated_member_use
                          onReorder: (oldIdx, newIdx) {
                            setState(() {
                              if (newIdx > oldIdx) newIdx -= 1;
                              final lesson = lessons.removeAt(oldIdx);
                              lessons.insert(newIdx, lesson);
                              for (int i = 0; i < lessons.length; i++) {
                                lessons[i]['orderIndex'] = i;
                              }
                            });
                          },
                          itemBuilder: (context, lIdx) {
                            final lesson = lessons[lIdx];
                            final dripDate = lesson['dripAvailableAt'] as String?;

                            return ListTile(
                              key: ValueKey(lesson['id']),
                              leading: Icon(_getContentIcon(lesson['contentType'] as String), color: theme.colorScheme.primary),
                              title: Text(lesson['title'] as String),
                              subtitle: dripDate != null
                                  ? Text('Drip Release: $dripDate', style: const TextStyle(color: Colors.orange, fontSize: 12))
                                  : const Text('Available immediately', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              trailing: IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  setState(() {
                                    lessons.removeAt(lIdx);
                                  });
                                },
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModuleDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Module'),
      ),
    );
  }
}
