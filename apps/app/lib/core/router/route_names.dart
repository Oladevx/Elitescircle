/// Route name constants for the entire ElitesCircle app.
/// All navigation uses these named constants — never hardcoded strings.
/// Full route tree implemented in Loop 5 (Navigation Shells).
abstract class RouteNames {
  // ── Auth ──────────────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String authCallback = '/auth/callback';
  static const String mentorApplication = '/mentor-application';
  static const String pending = '/pending';

  // ── Student Shell ─────────────────────────────────────────
  static const String studentHome = '/student/home';
  static const String studentMentors = '/student/mentors';
  static const String studentPrograms = '/student/my-programs';
  static const String studentLearning = '/student/learning/:programId';
  static const String studentCommunity = '/student/community/:programId';
  static const String studentPrayerRoom = '/student/prayer-room';
  static const String studentBookings = '/student/bookings';
  static const String studentLiveSessions = '/student/live-sessions';
  static const String studentStore = '/student/store';
  static const String studentEvents = '/student/events';
  static const String studentNotifications = '/student/notifications';
  static const String studentProfile = '/student/profile';

  // ── Mentor Shell ──────────────────────────────────────────
  static const String mentorDashboard = '/mentor/dashboard';
  static const String mentorPrograms = '/mentor/programs';
  static const String mentorCohorts = '/mentor/cohorts';
  static const String mentorStudents = '/mentor/students';
  static const String mentorLearning = '/mentor/learning';
  static const String mentorCommunity = '/mentor/community';
  static const String mentorBooking = '/mentor/booking';
  static const String mentorLiveSessions = '/mentor/live-sessions';
  static const String mentorPrayerRoom = '/mentor/prayer-room';
  static const String mentorStore = '/mentor/store';
  static const String mentorEvents = '/mentor/events';
  static const String mentorPayouts = '/mentor/payouts';
  static const String mentorAnalytics = '/mentor/analytics';
  static const String mentorNotifications = '/mentor/notifications';
  static const String mentorProfile = '/mentor/profile';

  // ── Admin Shell ───────────────────────────────────────────
  static const String adminDashboard = '/admin/dashboard';
  static const String adminUsers = '/admin/users';
  static const String adminVerification = '/admin/verification-queue';
  static const String adminPrograms = '/admin/programs';
  static const String adminPayments = '/admin/payments';
  static const String adminCommunity = '/admin/community';
  static const String adminEvents = '/admin/events';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminAuditLog = '/admin/audit-log';
  static const String adminNotifications = '/admin/notifications';
  static const String adminSettings = '/admin/settings';

  // ── Legal & Public ────────────────────────────────────────
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String help = '/help';
  static const String status = '/status';
  static const String publicMentorDetail = '/landing/mentors/:mentorId';
  static const String publicVerifyCertificate = '/verify-certificate/:certId';
  static const String publicRoadmap = '/roadmap';
  static const String deleteAccount = '/settings/delete-account';

  // ── Dev ───────────────────────────────────────────────────
  static const String devStyleGuide = '/dev/style-guide';
}
