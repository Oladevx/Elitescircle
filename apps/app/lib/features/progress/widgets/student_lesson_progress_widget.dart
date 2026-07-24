import 'package:flutter/material.dart';

/// Student Lesson Progress Widget (Loop 22)
/// Displays per-lesson-type completion state, PDF mark-as-read trigger, watch %, and overall program completion percentage.
class StudentLessonProgressWidget extends StatefulWidget {
  const StudentLessonProgressWidget({
    required this.lessonTitle,
    required this.contentType, // 'video', 'audio', 'pdf', 'slides', 'quiz', 'assignment'
    required this.status, // 'not_started', 'in_progress', 'completed'
    this.watchPercentage = 0,
    this.quizPassed,
    this.assignmentGraded = false,
    this.onMarkCompleted,
    super.key,
  });

  final String lessonTitle;
  final String contentType;
  final String status;
  final int watchPercentage;
  final bool? quizPassed;
  final bool assignmentGraded;
  final VoidCallback? onMarkCompleted;

  @override
  State<StudentLessonProgressWidget> createState() => _StudentLessonProgressWidgetState();
}

class _StudentLessonProgressWidgetState extends State<StudentLessonProgressWidget> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = widget.status == 'completed';

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: isCompleted ? Colors.green : Colors.grey,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.lessonTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    isCompleted ? 'COMPLETED' : widget.status.toUpperCase().replaceAll('_', ' '),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? Colors.green : Colors.orange,
                    ),
                  ),
                  backgroundColor: isCompleted ? Colors.green.withValues(alpha: 0.12) : Colors.orange.withValues(alpha: 0.12),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lesson Type Specific Completion Criteria Displays
            if (widget.contentType == 'video' || widget.contentType == 'audio') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Watch Progress: ${widget.watchPercentage}%', style: theme.textTheme.bodySmall),
                  const Text('Threshold: ≥90%', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: widget.watchPercentage / 100.0,
                color: isCompleted ? Colors.green : Colors.blueAccent,
                backgroundColor: Colors.grey[200],
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ] else if (widget.contentType == 'pdf' || widget.contentType == 'slides') ...[
              if (!isCompleted)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            setState(() => _isLoading = true);
                            await Future<void>.delayed(const Duration(milliseconds: 600));
                            if (mounted) {
                              setState(() => _isLoading = false);
                              widget.onMarkCompleted?.call();
                            }
                          },
                    icon: const Icon(Icons.task_alt_rounded, size: 18),
                    label: Text(_isLoading ? 'Marking...' : 'Mark as Read'),
                  ),
                )
              else
                const Text('Resource read & completed', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
            ] else if (widget.contentType == 'quiz') ...[
              Row(
                children: [
                  Icon(
                    widget.quizPassed == true ? Icons.verified_rounded : Icons.pending_rounded,
                    color: widget.quizPassed == true ? Colors.green : Colors.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.quizPassed == true ? 'Quiz Passed (Auto-completed)' : 'Quiz Pass Threshold Required',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: widget.quizPassed == true ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ] else if (widget.contentType == 'assignment') ...[
              Row(
                children: [
                  Icon(
                    widget.assignmentGraded ? Icons.assignment_turned_in_rounded : Icons.assignment_late_rounded,
                    color: widget.assignmentGraded ? Colors.green : Colors.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.assignmentGraded ? 'Assignment Graded (Auto-completed)' : 'Awaiting Mentor Grading',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: widget.assignmentGraded ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
