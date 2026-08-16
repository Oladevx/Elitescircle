import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/ai_assistant/models/ai_response.dart';
import 'package:elites_circle_app/features/ai_assistant/repositories/ai_assistant_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Semantic search over the mentor's published curriculum. Results quote the
/// mentor's own lesson text with the exact source — nothing is generated.
class AiDiscipleAssistantScreen extends StatefulWidget {
  const AiDiscipleAssistantScreen({super.key});

  @override
  State<AiDiscipleAssistantScreen> createState() =>
      _AiDiscipleAssistantScreenState();
}

class _MentorOption {
  const _MentorOption({required this.id, required this.name});

  final String id;
  final String name;
}

class _AiDiscipleAssistantScreenState extends State<AiDiscipleAssistantScreen> {
  final _questionController = TextEditingController();
  final SupabaseClient _client = Supabase.instance.client;

  bool _isLoadingMentors = true;
  bool _isSearching = false;
  String? _loadError;
  List<_MentorOption> _mentors = [];
  String? _selectedMentorId;
  AiResponse? _lastResponse;

  @override
  void initState() {
    super.initState();
    _loadMentors();
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _loadMentors() async {
    setState(() {
      _isLoadingMentors = true;
      _loadError = null;
    });

    try {
      final userId = _client.auth.currentUser!.id;
      final response = await _client
          .from('enrollments')
          .select(
            'programs(mentor_id, mentor_profiles(profiles(display_name)))',
          )
          .eq('student_id', userId);

      final mentors = <_MentorOption>[];
      final seen = <String>{};
      for (final row in (response as List).cast<Map<String, dynamic>>()) {
        final program = (row['programs'] as Map<String, dynamic>?) ?? const {};
        final mentorId = program['mentor_id'] as String?;
        if (mentorId == null || !seen.add(mentorId)) continue;

        final mentorProfile =
            (program['mentor_profiles'] as Map<String, dynamic>?) ?? const {};
        final profile = (mentorProfile['profiles'] as Map<String, dynamic>?) ?? const {};
        mentors.add(_MentorOption(
          id: mentorId,
          name: (profile['display_name'] as String?) ?? 'Your mentor',
        ));
      }

      if (!mounted) return;
      setState(() {
        _mentors = mentors;
        _selectedMentorId = mentors.isNotEmpty ? mentors.first.id : null;
        _isLoadingMentors = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load your mentors. Please try again.';
        _isLoadingMentors = false;
      });
    }
  }

  Future<void> _runSearch() async {
    final q = _questionController.text.trim();
    if (q.isEmpty || _selectedMentorId == null) return;

    setState(() => _isSearching = true);
    try {
      final repo = AiAssistantRepository();
      final response = await repo.askAssistant(
        mentorId: _selectedMentorId!,
        question: q,
      );
      if (mounted) setState(() => _lastResponse = response);
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Search failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Mentor Teachings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Mentor Teaching Search',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Search your mentor\'s published lessons. Results quote the curriculum '
              'directly and always cite the exact lesson they came from.',
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildMentorPicker(),
          ],
        ),
      ),
    );
  }

  Widget _buildMentorPicker() {
    if (_isLoadingMentors) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return ECEmptyState(
        title: 'Something went wrong',
        message: _loadError!,
        icon: Icons.error_outline_rounded,
        actionLabel: 'Retry',
        onAction: _loadMentors,
      );
    }

    if (_mentors.isEmpty) {
      return const ECEmptyState(
        title: 'No mentor teachings yet',
        message:
            'Enroll in a mentor\'s program to search their published curriculum here.',
        icon: Icons.school_outlined,
      );
    }

    final selectedName =
        _mentors.firstWhere((m) => m.id == _selectedMentorId).name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_mentors.length > 1) ...[
          DropdownButtonFormField<String>(
            initialValue: _selectedMentorId,
            decoration: const InputDecoration(
              labelText: 'Mentor',
              border: OutlineInputBorder(),
            ),
            items: _mentors
                .map((m) => DropdownMenuItem(value: m.id, child: Text(m.name)))
                .toList(),
            onChanged: (id) => setState(() => _selectedMentorId = id),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: Colors.purple.shade200),
          ),
          child: Row(
            children: [
              const Icon(Icons.lock_rounded, size: 18, color: Colors.purple),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Scoped exclusively to $selectedName\'s published teachings.',
                  style: const TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                      fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ECTextField(
          controller: _questionController,
          label: 'Search your mentor\'s lessons',
          hint: 'e.g., stewardship, leadership, prayer',
        ),
        const SizedBox(height: AppSpacing.md),
        ECButton(
          label: 'Search Teachings',
          isLoading: _isSearching,
          onPressed: _runSearch,
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_lastResponse != null) _buildResultCard(),
      ],
    );
  }

  Widget _buildResultCard() {
    final response = _lastResponse!;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: response.grounded
              ? Colors.purple.shade300
              : Colors.orange.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  response.grounded
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: response.grounded ? Colors.purple : Colors.orange,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  response.grounded
                      ? 'Match from Your Mentor\'s Curriculum'
                      : 'No Matching Teaching Found',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SelectableText(response.answer),
            const SizedBox(height: AppSpacing.lg),
            if (response.citations.isNotEmpty) ...[
              const Text('Sources:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 6),
              ...response.citations.map((c) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bookmark_rounded,
                          size: 14, color: Colors.purple),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '[Source: ${c.lessonTitle}]',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.purple,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
