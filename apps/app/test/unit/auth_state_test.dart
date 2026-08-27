import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

void main() {
  group('AuthState Hierarchy & Transitions', () {
    test('AuthInitial instantiate and equatable comparison', () {
      const state1 = AuthInitial();
      const state2 = AuthInitial();
      expect(state1, equals(state2));
      expect(state1.props, isEmpty);
    });

    test('AuthLoading instantiate and equatable comparison', () {
      const state1 = AuthLoading();
      const state2 = AuthLoading();
      expect(state1, equals(state2));
      expect(state1.props, isEmpty);
    });

    test('Unauthenticated instantiate and equatable comparison', () {
      const state1 = Unauthenticated();
      const state2 = Unauthenticated();
      expect(state1, equals(state2));
      expect(state1.props, isEmpty);
    });

    test('AwaitingVerification contains email and compares correctly', () {
      const state1 = AwaitingVerification('disciple@elitescircle.com');
      const state2 = AwaitingVerification('disciple@elitescircle.com');
      const state3 = AwaitingVerification('mentor@elitescircle.com');

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
      expect(state1.email, 'disciple@elitescircle.com');
      expect(state1.props, ['disciple@elitescircle.com']);
    });

    test('AuthError holds error message accurately', () {
      const error1 = AuthError('Invalid login credentials');
      const error2 = AuthError('Invalid login credentials');
      const error3 = AuthError('Network timeout');

      expect(error1, equals(error2));
      expect(error1, isNot(equals(error3)));
      expect(error1.message, 'Invalid login credentials');
      expect(error1.props, ['Invalid login credentials']);
    });

    test('Authenticated state captures user, roles, and verified flag', () {
      final user = User(
        id: 'usr-1001',
        appMetadata: {'provider': 'email'},
        userMetadata: {'full_name': 'Brother Emmanuel'},
        aud: 'authenticated',
        createdAt: '2026-08-25T00:00:00.000Z',
      );

      final authStudent = Authenticated(
        user: user,
        role: 'student',
        isEmailVerified: true,
      );

      expect(authStudent.role, 'student');
      expect(authStudent.isEmailVerified, isTrue);
      expect(authStudent.user.id, 'usr-1001');

      final authMentor = Authenticated(
        user: user,
        role: 'mentor',
        isEmailVerified: false,
      );

      expect(authMentor.role, 'mentor');
      expect(authMentor.isEmailVerified, isFalse);
      expect(authStudent, isNot(equals(authMentor)));
    });
  });
}
