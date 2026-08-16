import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Auth state hierarchy for Riverpod AuthNotifier.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated({
    required this.user,
    required this.role,
    required this.isEmailVerified,
  });

  final User user;
  final String role; // 'student' | 'mentor' | 'admin'
  final bool isEmailVerified;

  @override
  List<Object?> get props => [user.id, role, isEmailVerified];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Signup succeeded but email confirmation is pending — no session exists yet.
final class AwaitingVerification extends AuthState {
  const AwaitingVerification(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
