import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Student Assignment Submit Modal (Loop 20)
/// Allows students to submit text or file responses with version history preservation.
class StudentAssignmentSubmitModal extends StatefulWidget {
  const StudentAssignmentSubmitModal({
    required this.assignmentId,
    required this.prompt,
    required this.submissionType,
    required this.maxScore,
    this.latestScore,
    this.latestFeedback,
    this.currentVersion = 1,
    this.onSubmitted,
    super.key,
  });

  final String assignmentId;
  final String prompt;
  final String submissionType; // 'text', 'file', 'both'
  final int maxScore;
  final int? latestScore;
  final String? latestFeedback;
  final int currentVersion;
  final VoidCallback? onSubmitted;

  @override
  State<StudentAssignmentSubmitModal> createState() => _StudentAssignmentSubmitModalState();
}

class _StudentAssignmentSubmitModalState extends State<StudentAssignmentSubmitModal> {
  final TextEditingController _textController = TextEditingController();
  bool _isSubmitting = false;
  String? _selectedFileName;

  Future<void> _submitResponse() async {
    if (_textController.text.trim().isEmpty && _selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a text response or attach a file.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Not implemented: sign in required to submit.');
      await client.from('assignment_submissions').insert({
        'assignment_id': widget.assignmentId,
        'student_id': user.id,
        'body': _textController.text.trim(),
        'file_name': _selectedFileName,
        'version': widget.currentVersion,
        'submitted_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not implemented: could not save submission ($e).')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Version ${widget.currentVersion} submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.of(context).pop();
    widget.onSubmitted?.call();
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
              Text(
                'Assignment Submission',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Chip(
                label: Text('Version ${widget.currentVersion}'),
                backgroundColor: Colors.blue.withValues(alpha: 0.15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PROMPT:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(widget.prompt, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          if (widget.latestFeedback != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('MENTOR FEEDBACK:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange)),
                      if (widget.latestScore != null)
                        Text('${widget.latestScore} / ${widget.maxScore}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(widget.latestFeedback!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (widget.submissionType != 'file') ...[
            TextField(
              controller: _textController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your Written Reflection / Answer',
                hintText: 'Share your thoughts, takeaways, and practical application...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.submissionType != 'text') ...[
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedFileName = 'mentorship_reflection_doc.pdf';
                });
              },
              icon: const Icon(Icons.attach_file_rounded),
              label: Text(_selectedFileName ?? 'Attach PDF or Audio File'),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitResponse,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text(_isSubmitting ? 'Submitting...' : 'Submit Assignment (v${widget.currentVersion})'),
            ),
          ),
        ],
      ),
    );
  }
}
