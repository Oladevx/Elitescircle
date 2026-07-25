import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/data/repositories/auth_repository.dart';
import 'package:kingdom_mentor_app/state/auth/auth_notifier.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

final currentUserProvider = Provider((ref) {
  final state = ref.watch(authStateNotifierProvider);
  if (state is Authenticated) {
    return state.user;
  }
  return null;
});

final userRoleProvider = Provider<String?>((ref) {
  final state = ref.watch(authStateNotifierProvider);
  if (state is Authenticated) {
    return state.role;
  }
  return null;
});
