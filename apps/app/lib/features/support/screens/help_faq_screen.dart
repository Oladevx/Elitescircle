import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  final _searchController = TextEditingController();

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do live 1-on-1 mentorship bookings work?',
      'answer': 'Students select an open availability slot on the mentor profile, complete checkout via Stripe, and receive an instant calendar invite with a secure Jitsi video room link.',
    },
    {
      'question': 'What is the refund policy for programs & events?',
      'answer': 'Refund requests submitted prior to the cohort start date are processed automatically back to the original payment method.',
    },
    {
      'question': 'How does the AI Disciple Assistant work?',
      'answer': 'The AI Disciple assistant answers questions strictly using your mentor uploaded teachings with exact source citations.',
    },
    {
      'question': 'How are mentor earnings paid out?',
      'answer': 'Earnings are transferred weekly to your connected Stripe account after the standard 10% platform fee deduction.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filtered = _faqs.where((f) => query.isEmpty || f['question']!.toLowerCase().contains(query) || f['answer']!.toLowerCase().contains(query)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQ Center'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How can we help you today?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              ECTextField(
                controller: _searchController,
                label: 'Search Knowledge Base & Frequently Asked Questions',
                hint: 'e.g. Refunds, Bookings, AI Assistant...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: ExpansionTile(
                        title: Text(item['question']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(item['answer']!, style: const TextStyle(height: 1.5)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
