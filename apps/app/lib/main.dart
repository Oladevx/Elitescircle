import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/features/student/dashboard/screens/student_dashboard_home_screen.dart';
import 'package:kingdom_mentor_app/features/curriculum/screens/mentor_curriculum_builder_screen.dart';
import 'package:kingdom_mentor_app/features/assignments/screens/mentor_grading_screen.dart';
import 'package:kingdom_mentor_app/features/quizzes/screens/student_quiz_player_screen.dart';
import 'package:kingdom_mentor_app/features/payments/widgets/admin_refund_modal.dart';

void main() {
  runApp(const ElitesCircleApp());
}

class ElitesCircleApp extends StatelessWidget {
  const ElitesCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElitesCircle Platform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD97706),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardColor: const Color(0xFF1E293B),
      ),
      home: const ElitesCircleMainShell(),
    );
  }
}

class ElitesCircleMainShell extends StatefulWidget {
  const ElitesCircleMainShell({super.key});

  @override
  State<ElitesCircleMainShell> createState() => _ElitesCircleMainShellState();
}

class _ElitesCircleMainShellState extends State<ElitesCircleMainShell> {
  int _selectedRoleIndex = 0; // 0 = Student, 1 = Mentor, 2 = Admin
  int _selectedNavIndex = 0;

  final List<String> _roles = ['Student Workspace', 'Mentor Workspace', 'Admin Workspace'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
            const SizedBox(width: 8),
            const Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _selectedRoleIndex == 0
                    ? Colors.blue.withValues(alpha: 0.2)
                    : _selectedRoleIndex == 1
                        ? Colors.purple.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _roles[_selectedRoleIndex],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _selectedRoleIndex == 0
                      ? Colors.blueAccent
                      : _selectedRoleIndex == 1
                          ? Colors.purpleAccent
                          : Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: 'Switch User Role / View',
            onSelected: (index) {
              setState(() {
                _selectedRoleIndex = index;
                _selectedNavIndex = 0;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 0, child: Text('🎓 Switch to Student Role')),
              const PopupMenuItem(value: 1, child: Text('👨‍🏫 Switch to Mentor Role')),
              const PopupMenuItem(value: 2, child: Text('🛡️ Switch to Admin Role')),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(_selectedRoleIndex == 0 ? 'Sarah Jenkins (Student)' : _selectedRoleIndex == 1 ? 'Dr. Emmanuel Vance (Mentor)' : 'Platform Admin'),
              accountEmail: Text(_selectedRoleIndex == 0 ? 'student@elitescircle.com' : _selectedRoleIndex == 1 ? 'mentor@elitescircle.com' : 'admin@elitescircle.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.amber,
                child: Text(_selectedRoleIndex == 0 ? 'S' : _selectedRoleIndex == 1 ? 'M' : 'A', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              ),
              decoration: const BoxDecoration(color: Color(0xFF1E293B)),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded),
              title: const Text('Student Learning Dashboard'),
              selected: _selectedRoleIndex == 0 && _selectedNavIndex == 0,
              onTap: () {
                setState(() {
                  _selectedRoleIndex = 0;
                  _selectedNavIndex = 0;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz_rounded),
              title: const Text('Interactive Quiz Player'),
              selected: _selectedRoleIndex == 0 && _selectedNavIndex == 1,
              onTap: () {
                setState(() {
                  _selectedRoleIndex = 0;
                  _selectedNavIndex = 1;
                });
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.architecture_rounded),
              title: const Text('Mentor Curriculum Builder'),
              selected: _selectedRoleIndex == 1 && _selectedNavIndex == 0,
              onTap: () {
                setState(() {
                  _selectedRoleIndex = 1;
                  _selectedNavIndex = 0;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment_turned_in_rounded),
              title: const Text('Submissions & Grading Roster'),
              selected: _selectedRoleIndex == 1 && _selectedNavIndex == 1,
              onTap: () {
                setState(() {
                  _selectedRoleIndex = 1;
                  _selectedNavIndex = 1;
                });
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.gavel_rounded),
              title: const Text('Admin Refund & Access Revocation'),
              selected: _selectedRoleIndex == 2 && _selectedNavIndex == 0,
              onTap: () {
                setState(() {
                  _selectedRoleIndex = 2;
                  _selectedNavIndex = 0;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_selectedRoleIndex == 0) {
      // Student Workspace
      if (_selectedNavIndex == 0) {
        return const StudentDashboardHomeScreen();
      } else {
        return const StudentQuizPlayerScreen();
      }
    } else if (_selectedRoleIndex == 1) {
      // Mentor Workspace
      if (_selectedNavIndex == 0) {
        return const MentorCurriculumBuilderScreen();
      } else {
        return const MentorGradingScreen();
      }
    } else {
      // Admin Workspace
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.admin_panel_settings_rounded, size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              const Text('Admin Management Console', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Manage mentor verifications, user suspensions, payout ledgers, and refund policies.'),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => AdminRefundModal(
                      paymentId: 'pay_demo_101',
                      userName: 'Sarah Jenkins',
                      programTitle: 'Executive Leadership Cohort',
                      amountCents: 15000,
                      currency: 'USD',
                      paymentDate: DateTime.now().subtract(const Duration(days: 5)),
                    ),
                  );
                },
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Open Admin Refund & Access Revocation Modal'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      );
    }
  }
}
