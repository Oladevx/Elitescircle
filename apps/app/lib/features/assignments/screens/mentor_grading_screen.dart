import 'package:flutter/material.dart';

/// Mentor Grading Screen (Loop 20)
/// Allows mentors to review student submissions, inspect version history, score, and provide feedback.
class MentorGradingScreen extends StatefulWidget {
  const MentorGradingScreen({super.key});

  @override
  State<MentorGradingScreen> createState() => _MentorGradingScreenState();
}

class _MentorGradingScreenState extends State<MentorGradingScreen> {
  final List<Map<String, dynamic>> _submissions = [
    {
      'id': 'sub_1',
      'studentName': 'Sarah Jenkins',
      'studentEmail': 'sarah@example.com',
      'version': 2,
      'textContent': 'I applied the covenant principles by setting weekly accountability sessions with my mentee. The framework has transformed our clarity.',
      'fileName': 'reflection_v2.pdf',
      'score': null,
      'feedback': null,
      'status': 'submitted',
      'submittedAt': '2026-07-24 10:30',
    },
    {
      'id': 'sub_2',
      'studentName': 'David Miller',
      'studentEmail': 'david@example.com',
      'version': 1,
      'textContent': 'Completed the reflection exercise on spiritual formation habits.',
      'fileName': null,
      'score': 92,
      'feedback': 'Excellent depth of insight David! Keep pressing forward.',
      'status': 'graded',
      'submittedAt': '2026-07-23 15:45',
    },
  ];

  void _showGradingModal(Map<String, dynamic> submission) {
    final scoreController = TextEditingController(text: submission['score']?.toString() ?? '');
    final feedbackController = TextEditingController(text: submission['feedback'] as String? ?? '');
    var resubmitRequested = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Grade: ${submission['studentName']}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Chip(label: Text('Version ${submission['version']}')),
              ],
            ),
            const SizedBox(height: 12),
            Text('SUBMISSION TEXT:', style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(submission['textContent'] as String, style: const TextStyle(fontSize: 14)),
            if (submission['fileName'] != null) ...[
              const SizedBox(height: 8),
              Chip(
                avatar: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                label: Text(submission['fileName'] as String),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            TextField(
              controller: scoreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Score (out of 100)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: feedbackController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Mentor Feedback & Guidance',
                hintText: 'Praise strong points and suggest practical next steps...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Request Resubmission (Allows v3)'),
              value: resubmitRequested,
              onChanged: (val) {
                if (val != null) setState(() => resubmitRequested = val);
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final scoreInt = int.tryParse(scoreController.text) ?? 0;
                  setState(() {
                    submission['score'] = scoreInt;
                    submission['feedback'] = feedbackController.text.trim();
                    submission['status'] = resubmitRequested ? 'resubmission_requested' : 'graded';
                  });
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Grade & feedback issued to student!'), backgroundColor: Colors.green),
                  );
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Submit Grade & Notify Student'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignment Submissions Roster'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _submissions.length,
        itemBuilder: (context, index) {
          final sub = _submissions[index];
          final isGraded = sub['status'] == 'graded';

          return Card(
            margin: const EdgeInsets.only(bottom: 12.0),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isGraded ? Colors.green.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.15),
                child: Icon(
                  isGraded ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                  color: isGraded ? Colors.green : Colors.orange,
                ),
              ),
              title: Text(
                sub['studentName'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'v${sub['version']} • Submitted ${sub['submittedAt']}\n${sub['textContent']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (sub['score'] != null)
                    Text(
                      '${sub['score']}/100',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.green),
                    )
                  else
                    const Chip(
                      label: Text('NEEDS GRADING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      backgroundColor: Colors.amber,
                    ),
                ],
              ),
              onTap: () => _showGradingModal(sub),
            ),
          );
        },
      ),
    );
  }
}
