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
      title: 'ElitesCircle Leadership Academy',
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
      home: const ElitesCircleAppFlow(),
    );
  }
}

enum AppViewState { publicHome, login, signup, authenticatedWorkspace }

class ElitesCircleAppFlow extends StatefulWidget {
  const ElitesCircleAppFlow({super.key});

  @override
  State<ElitesCircleAppFlow> createState() => _ElitesCircleAppFlowState();
}

class _ElitesCircleAppFlowState extends State<ElitesCircleAppFlow> {
  AppViewState _currentViewState = AppViewState.publicHome;
  int _authenticatedRole = 0; // 0 = Student, 1 = Mentor, 2 = Admin
  int _selectedStudentTab = 0; // 0 = Dashboard, 1 = Quiz
  int _selectedMentorTab = 0; // 0 = Curriculum, 1 = Grading

  final TextEditingController _emailController = TextEditingController(text: 'student@elitescircle.com');
  final TextEditingController _passwordController = TextEditingController(text: 'Password123!');

  void _signIn(int role) {
    setState(() {
      _authenticatedRole = role;
      _currentViewState = AppViewState.authenticatedWorkspace;
    });
  }

  void _signOut() {
    setState(() {
      _currentViewState = AppViewState.publicHome;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentViewState) {
      case AppViewState.publicHome:
        return _buildPublicLandingPage();
      case AppViewState.login:
        return _buildAuthPage(isSignUp: false);
      case AppViewState.signup:
        return _buildAuthPage(isSignUp: true);
      case AppViewState.authenticatedWorkspace:
        return _buildAuthenticatedShell();
    }
  }

  // 1. PUBLIC LANDING & HOME PAGE
  Widget _buildPublicLandingPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.workspace_premium_rounded, color: Colors.amber),
            SizedBox(width: 8),
            Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _emailController.text = 'student@elitescircle.com';
                _currentViewState = AppViewState.login;
              });
            },
            child: const Text('Sign In', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentViewState = AppViewState.signup;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber[700],
              foregroundColor: Colors.black,
            ),
            child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO BANNER SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      '👑 ELITESCIRCLE ACADEMY',
                      style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Empowering High-Impact Leaders &\nVerified Mentorship Cohorts',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 1.2),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Connect with world-class mentors, master structured video & PDF modules, complete interactive quizzes, and earn verifiable public credentials.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _emailController.text = 'student@elitescircle.com';
                            _signIn(0);
                          });
                        },
                        icon: const Icon(Icons.explore_rounded),
                        label: const Text('Explore Demo as Student'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber[700],
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _emailController.text = 'mentor@elitescircle.com';
                            _signIn(1);
                          });
                        },
                        icon: const Icon(Icons.school_rounded),
                        label: const Text('Access Mentor Portal'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _emailController.text = 'admin@elitescircle.com';
                            _signIn(2);
                          });
                        },
                        icon: const Icon(Icons.admin_panel_settings_rounded, color: Colors.redAccent),
                        label: const Text('Admin Console', style: TextStyle(color: Colors.redAccent)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // FEATURED PROGRAMS CAROUSEL / GRID
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Featured Mentorship Programs', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Chip(label: Text('LEADERSHIP'), backgroundColor: Colors.amber),
                                const SizedBox(height: 8),
                                const Text('Executive Leadership & Mastery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('Instructor: Dr. Emmanuel Vance • 6 Weeks'),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('\$150 USD', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                                    ElevatedButton(
                                      onPressed: () => _signIn(0),
                                      child: const Text('Enroll Now'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. AUTHENTICATION (LOGIN / SIGNUP PAGE)
  Widget _buildAuthPage({required bool isSignUp}) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _currentViewState = AppViewState.publicHome),
        ),
        title: Text(isSignUp ? 'Create ElitesCircle Account' : 'Sign In to ElitesCircle'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(28.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 32),
                    const SizedBox(width: 8),
                    Text(
                      isSignUp ? 'Join ElitesCircle' : 'Welcome Back',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Quick Test Account Preset:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.person, size: 14),
                      label: const Text('Student'),
                      onPressed: () {
                        setState(() {
                          _emailController.text = 'student@elitescircle.com';
                          _authenticatedRole = 0;
                        });
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.school, size: 14),
                      label: const Text('Mentor'),
                      onPressed: () {
                        setState(() {
                          _emailController.text = 'mentor@elitescircle.com';
                          _authenticatedRole = 1;
                        });
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.security, size: 14),
                      label: const Text('Admin'),
                      onPressed: () {
                        setState(() {
                          _emailController.text = 'admin@elitescircle.com';
                          _authenticatedRole = 2;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _signIn(_authenticatedRole),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(isSignUp ? 'Create Account' : 'Sign In', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 3. AUTHENTICATED WORKSPACE SHELL (STUDENT, MENTOR, ADMIN)
  Widget _buildAuthenticatedShell() {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
            const SizedBox(width: 8),
            Text(
              _authenticatedRole == 0 ? 'Student Workspace' : _authenticatedRole == 1 ? 'Mentor Workspace' : 'Admin Console',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out to Home Page',
            onPressed: _signOut,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(_authenticatedRole == 0 ? 'Sarah Jenkins' : _authenticatedRole == 1 ? 'Dr. Emmanuel Vance' : 'Platform Administrator'),
              accountEmail: Text(_emailController.text),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.amber,
                child: Text(_authenticatedRole == 0 ? 'S' : _authenticatedRole == 1 ? 'M' : 'A', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              ),
              decoration: const BoxDecoration(color: Color(0xFF1E293B)),
            ),
            if (_authenticatedRole == 0) ...[
              ListTile(
                leading: const Icon(Icons.dashboard_rounded),
                title: const Text('Student Learning Dashboard'),
                selected: _selectedStudentTab == 0,
                onTap: () {
                  setState(() => _selectedStudentTab = 0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.quiz_rounded),
                title: const Text('Interactive Quiz Player'),
                selected: _selectedStudentTab == 1,
                onTap: () {
                  setState(() => _selectedStudentTab = 1);
                  Navigator.pop(context);
                },
              ),
            ],
            if (_authenticatedRole == 1) ...[
              ListTile(
                leading: const Icon(Icons.architecture_rounded),
                title: const Text('Curriculum Builder'),
                selected: _selectedMentorTab == 0,
                onTap: () {
                  setState(() => _selectedMentorTab = 0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.assignment_turned_in_rounded),
                title: const Text('Submissions & Grading Roster'),
                selected: _selectedMentorTab == 1,
                onTap: () {
                  setState(() => _selectedMentorTab = 1);
                  Navigator.pop(context);
                },
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home_rounded),
              title: const Text('Return to Public Home Page'),
              onTap: () {
                Navigator.pop(context);
                _signOut();
              },
            ),
          ],
        ),
      ),
      body: _buildWorkspaceBody(),
    );
  }

  Widget _buildWorkspaceBody() {
    if (_authenticatedRole == 0) {
      return _selectedStudentTab == 0 ? const StudentDashboardHomeScreen() : const StudentQuizPlayerScreen();
    } else if (_authenticatedRole == 1) {
      return _selectedMentorTab == 0 ? const MentorCurriculumBuilderScreen() : const MentorGradingScreen();
    } else {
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
