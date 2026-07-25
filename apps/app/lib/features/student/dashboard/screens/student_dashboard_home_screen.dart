import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';

/// Student Dashboard Home Screen (Loop 24)
/// Unified home screen surfacing active enrollments, completion progress, certificates, placeholders, and empty state.
class StudentDashboardHomeScreen extends StatefulWidget {
  const StudentDashboardHomeScreen({super.key});

  @override
  State<StudentDashboardHomeScreen> createState() => _StudentDashboardHomeScreenState();
}

class _StudentDashboardHomeScreenState extends State<StudentDashboardHomeScreen> {
  // Simulated student dashboard state
  final String _studentName = 'Sarah Jenkins';
  final int _overallProgress = 65;

  final List<Map<String, dynamic>> _enrolledPrograms = [
    {
      'id': 'prog_1',
      'title': 'Executive Elites Leadership & Discipleship',
      'mentorName': 'Dr. Emmanuel Vance',
      'completionPercentage': 80,
    },
    {
      'id': 'prog_2',
      'title': 'Biblical Theology & Covenant Formation',
      'mentorName': 'Pastor Hannah Wright',
      'completionPercentage': 50,
    },
  ];

  final List<Map<String, dynamic>> _certificates = [
    {
      'id': 'cert_1',
      'verifyCode': 'KM-2026-8F92A1',
      'programTitle': 'Foundations of Elites Circleship',
      'issuedAt': '2026-07-20',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasEnrollments = _enrolledPrograms.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Learning Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.go(RouteNames.studentNotifications),
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: !hasEnrollments
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.school_rounded, size: 64, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Welcome to ElitesCircle!',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You are not enrolled in any mentorship programs yet. Explore curated programs from verified ElitesCircle mentors to begin your journey.',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.go(RouteNames.studentMentors),
                      icon: const Icon(Icons.explore_rounded),
                      label: const Text('Browse Program Directory'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Header Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                            child: Text(
                              _studentName.substring(0, 1),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: theme.colorScheme.primary),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back, $_studentName!',
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Overall Progress: $_overallProgress% across ${_enrolledPrograms.length} active programs',
                                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$_overallProgress%',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Enrolled Programs Section
                  Text('Enrolled Programs (${_enrolledPrograms.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._enrolledPrograms.map((prog) {
                    final pct = prog['completionPercentage'] as int;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.withValues(alpha: 0.12),
                          child: const Icon(Icons.book_rounded, color: Colors.blueAccent),
                        ),
                        title: Text(prog['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Mentor: ${prog['mentorName']}'),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: pct / 100.0,
                              color: pct == 100 ? Colors.green : Colors.blueAccent,
                              backgroundColor: Colors.grey[200],
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                        trailing: Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        onTap: () {},
                      ),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Earned Certificates Shelf (Loop 23 Integration)
                  if (_certificates.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Earned Certificates (${_certificates.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._certificates.map((cert) {
                      return Card(
                        color: Colors.amber.withValues(alpha: 0.08),
                        margin: const EdgeInsets.only(bottom: 12.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.amber.withValues(alpha: 0.4)),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.verified_rounded, color: Colors.amber, size: 28),
                          title: Text(cert['programTitle'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Verify Code: ${cert['verifyCode']} • Issued ${cert['issuedAt']}'),
                          trailing: const Icon(Icons.download_rounded, color: Colors.amber),
                          onTap: () {},
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],

                  // Placeholder Widget: Upcoming Live Sessions (Loop 29 Integration)
                  Card(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Upcoming Live Sessions', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                              const Chip(
                                label: Text('LOOP 29 FEATURE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                                backgroundColor: Colors.purple,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.video_call_rounded, color: Colors.purple, size: 32),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Weekly Live Mentorship Q&A', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Dr. Emmanuel Vance • In 2 days', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => context.go(RouteNames.studentBookings),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
                                child: const Text('Join Call'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Placeholder Widget: Recent Community Activity (Loop 25 Integration)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Community Activity Feed', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                              const Chip(
                                label: Text('LOOP 25 FEATURE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                                backgroundColor: Colors.teal,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.forum_rounded, color: Colors.teal, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Sarah Jenkins shared a reflection', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Foundations Cohort • 2 hours ago', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
