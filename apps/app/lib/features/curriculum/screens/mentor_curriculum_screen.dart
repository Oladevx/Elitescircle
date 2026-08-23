import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';

class MentorCurriculumScreen extends StatefulWidget {
  const MentorCurriculumScreen({super.key});

  @override
  State<MentorCurriculumScreen> createState() => _MentorCurriculumScreenState();
}

class _MentorCurriculumScreenState extends State<MentorCurriculumScreen> {
  final List<Map<String, dynamic>> _modules = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Curriculum & Content Management'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Program Modules & Lessons',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                              'Publish video lectures, PDF guides, assignments, and trigger AI study companion generation.'),
                        ],
                      ),
                    ),
                    ECButton(
                      label: 'Add Module',
                      icon: Icons.add,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Opening module creation dialog...')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_modules.isEmpty)
                  ECEmptyState(
                    title: 'No Modules Added Yet',
                    message:
                        'Create your first curriculum module to organize video teachings, reading guides, and study exercises.',
                    actionLabel: '+ Add First Module',
                    onAction: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Opening module creation dialog...')),
                      );
                    },
                  )
                else
                  ..._modules.map((m) => const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
