import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/enrollments/widgets/paystack_checkout_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class StudentMentorDirectoryScreen extends StatefulWidget {
  const StudentMentorDirectoryScreen({super.key});

  @override
  State<StudentMentorDirectoryScreen> createState() => _StudentMentorDirectoryScreenState();
}

class _StudentMentorDirectoryScreenState extends State<StudentMentorDirectoryScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  final List<Map<String, dynamic>> _mentors = [
    {
      'id': 'mentor-1',
      'name': 'Dr. Sarah Vance',
      'title': 'Executive Leadership & Spiritual Formation Mentor',
      'rating': 4.95,
      'reviews': 48,
      'bio': '20+ years of executive coaching in fortune 500 companies and ministry leadership.',
      'category': 'Leadership',
      'hourlyRate': 150,
      'avatar': 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400',
    },
    {
      'id': 'mentor-2',
      'name': 'Pastor Marcus Vance',
      'title': 'Kingdom Business Stewardship & Capital Mentor',
      'rating': 4.88,
      'reviews': 32,
      'bio': 'Specializing in 10% tithing structures, ethical capital allocation, and venture stewardship.',
      'category': 'Business',
      'hourlyRate': 200,
      'avatar': 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400',
    },
    {
      'id': 'mentor-3',
      'name': 'Deborah Okonjo',
      'title': 'Marketplace Ministry & Career Growth Mentor',
      'rating': 4.92,
      'reviews': 26,
      'bio': 'Empowering young professionals to excel in corporate environments with biblical integrity.',
      'category': 'Career',
      'hourlyRate': 120,
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final query = _searchController.text.toLowerCase();

    final filtered = _mentors.where((m) {
      final matchesCat = _selectedCategory == 'All' || m['category'] == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          (m['name'] as String).toLowerCase().contains(query) ||
          (m['title'] as String).toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kingdom Mentor Directory'),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Connect with Verified Faith-Based Mentors',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text('Search by expertise, rating, and spiritual alignment for 1-on-1 and cohort guidance.'),
              const SizedBox(height: AppSpacing.lg),

              ECTextField(
                controller: _searchController,
                label: 'Search Mentors by Name or Expertise',
                hint: 'e.g. Sarah Vance, Leadership, Business...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Leadership', 'Business', 'Career'].map((cat) {
                    final isSel = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSel,
                        label: Text(cat),
                        onSelected: (val) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Grid / List
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : 1,
                    childAspectRatio: isDesktop ? 0.9 : 1.3,
                    crossAxisSpacing: AppSpacing.lg,
                    mainAxisSpacing: AppSpacing.lg,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final m = filtered[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.purple.shade100,
                                  child: Text(
                                    (m['name'] as String).substring(0, 1),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m['name'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${m['rating']} (${m['reviews']} reviews)',
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              m['title'],
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple, fontSize: 13),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              m['bio'],
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, height: 1.4),
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${m['hourlyRate']}/hr',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                ECButton(
                                  label: 'Enroll via Paystack',
                                  size: ECButtonSize.small,
                                  onPressed: () {
                                    PaystackCheckoutModal.show(
                                      context,
                                      programTitle: 'Mentorship Program with ${m['name']}',
                                      mentorName: m['name'] as String,
                                      amountFormatted: '\$${m['hourlyRate']}.00',
                                      amountCents: ((m['hourlyRate'] as int) * 100),
                                    );
                                  },
                                ),
                              ],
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
        ),
      ),
    );
  }
}
