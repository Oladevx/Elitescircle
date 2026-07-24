import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_avatar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_empty_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_text_field.dart';

/// Mentor Program Roster Screen (Loop 12)
class MentorRosterScreen extends StatefulWidget {
  const MentorRosterScreen({
    this.programId,
    this.programTitle = 'Kingdom Leadership Cohort',
    super.key,
  });

  final String? programId;
  final String programTitle;

  @override
  State<MentorRosterScreen> createState() => _MentorRosterScreenState();
}

class _MentorRosterScreenState extends State<MentorRosterScreen> {
  final _searchController = TextEditingController();

  final List<Map<String, dynamic>> _roster = [
    {
      'id': 'e1',
      'studentName': 'Emmanuel Adebayo',
      'email': 'emmanuel.a@example.com',
      'enrolledAt': '2026-07-20',
      'status': 'active',
      'cohortName': 'Fall 2026 Cohort',
    },
    {
      'id': 'e2',
      'studentName': 'Grace Kante',
      'email': 'grace.k@example.com',
      'enrolledAt': '2026-07-21',
      'status': 'active',
      'cohortName': 'Fall 2026 Cohort',
    },
    {
      'id': 'e3',
      'studentName': 'Joshua Nwachukwu',
      'email': 'joshua.n@example.com',
      'enrolledAt': '2026-07-22',
      'status': 'pending_payment',
      'cohortName': 'Fall 2026 Cohort',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = _searchController.text.trim().toLowerCase();
    final filtered = _roster.where((item) {
      final name = (item['studentName'] as String).toLowerCase();
      final email = (item['email'] as String).toLowerCase();
      return search.isEmpty || name.contains(search) || email.contains(search);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Student Roster — ${widget.programTitle}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: KMTextField(
              controller: _searchController,
              hint: 'Search enrolled students by name or email...',
              prefixIcon: const Icon(Icons.search_rounded),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const KMEmptyState(
                    title: 'No Students Found',
                    message: 'No active or pending enrollments match your search query.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isPending = item['status'] == 'pending_payment';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: KMCard(
                          title: item['studentName'] as String,
                          subtitle: '${item['email']} • Enrolled ${item['enrolledAt']}',
                          action: KMBadge(
                            label: isPending ? 'PENDING PAYMENT' : 'ACTIVE',
                            variant: isPending ? KMBadgeVariant.warning : KMBadgeVariant.success,
                          ),
                          child: Row(
                            children: [
                              KMAvatar(
                                name: item['studentName'] as String,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Cohort: ${item['cohortName']}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
