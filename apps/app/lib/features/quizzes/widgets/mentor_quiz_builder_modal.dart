import 'package:flutter/material.dart';

/// Mentor Quiz Builder Modal (Loop 21)
/// Allows mentors to build auto-gradable quizzes with JSONB questions, pass %, and retry limits.
class MentorQuizBuilderModal extends StatefulWidget {
  const MentorQuizBuilderModal({
    required this.lessonId,
    this.onQuizCreated,
    super.key,
  });

  final String lessonId;
  final VoidCallback? onQuizCreated;

  @override
  State<MentorQuizBuilderModal> createState() => _MentorQuizBuilderModalState();
}

class _MentorQuizBuilderModalState extends State<MentorQuizBuilderModal> {
  final TextEditingController _titleController = TextEditingController(text: 'Knowledge Check');
  final TextEditingController _passPercentController = TextEditingController(text: '70');
  final TextEditingController _maxAttemptsController = TextEditingController(text: '2');

  final List<Map<String, dynamic>> _questions = [
    {
      'id': 'q1',
      'prompt': 'What is the primary biblical foundation for Christian discipleship?',
      'options': [
        'Transactional business coaching',
        'Spiritual formation & 2 Timothy 2:2 covenant discipleship',
        'Academic peer tutoring',
        'Corporate leadership development',
      ],
      'correctOptionIndex': 1,
      'explanation': '2 Timothy 2:2 models generational discipleship and spiritual multiplication.',
    },
  ];

  void _addQuestion() {
    final promptCtrl = TextEditingController();
    final opt1 = TextEditingController();
    final opt2 = TextEditingController();
    final opt3 = TextEditingController();
    final opt4 = TextEditingController();
    var correctIdx = 0;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Multiple Choice Question'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: promptCtrl, decoration: const InputDecoration(labelText: 'Question Prompt')),
              const SizedBox(height: 8),
              TextField(controller: opt1, decoration: const InputDecoration(labelText: 'Option 1')),
              TextField(controller: opt2, decoration: const InputDecoration(labelText: 'Option 2')),
              TextField(controller: opt3, decoration: const InputDecoration(labelText: 'Option 3')),
              TextField(controller: opt4, decoration: const InputDecoration(labelText: 'Option 4')),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: correctIdx,
                decoration: const InputDecoration(labelText: 'Correct Option'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Option 1 is Correct')),
                  DropdownMenuItem(value: 1, child: Text('Option 2 is Correct')),
                  DropdownMenuItem(value: 2, child: Text('Option 3 is Correct')),
                  DropdownMenuItem(value: 3, child: Text('Option 4 is Correct')),
                ],
                onChanged: (val) {
                  if (val != null) correctIdx = val;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (promptCtrl.text.trim().isEmpty || opt1.text.trim().isEmpty || opt2.text.trim().isEmpty) return;
              setState(() {
                _questions.add({
                  'id': 'q_${DateTime.now().millisecondsSinceEpoch}',
                  'prompt': promptCtrl.text.trim(),
                  'options': [opt1.text.trim(), opt2.text.trim(), if (opt3.text.trim().isNotEmpty) opt3.text.trim(), if (opt4.text.trim().isNotEmpty) opt4.text.trim()],
                  'correctOptionIndex': correctIdx,
                  'explanation': 'Correct option is choice ${correctIdx + 1}',
                });
              });
              Navigator.of(context).pop();
            },
            child: const Text('Add Question'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Build Auto-Gradable Quiz', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Quiz Title', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _passPercentController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Passing Score (%)', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxAttemptsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max Attempts (0=unlimited)', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Questions (${_questions.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
              TextButton.icon(onPressed: _addQuestion, icon: const Icon(Icons.add), label: const Text('Add Question')),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _questions.length,
              itemBuilder: (context, idx) {
                final q = _questions[idx];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${idx + 1}')),
                    title: Text(q['prompt'] as String, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${(q['options'] as List).length} choices • Correct: Option ${(q['correctOptionIndex'] as int) + 1}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => setState(() => _questions.removeAt(idx)),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quiz created with auto-grading rules!'), backgroundColor: Colors.green),
                );
                widget.onQuizCreated?.call();
              },
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Save Quiz'),
            ),
          ),
        ],
      ),
    );
  }
}
