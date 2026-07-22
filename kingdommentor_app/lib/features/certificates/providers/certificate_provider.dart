import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/certificates/models/certificate.dart';
import 'package:kingdommentor_app/features/certificates/repositories/certificate_repository.dart';

final certificateRepositoryProvider = Provider<CertificateRepository>((ref) {
  return CertificateRepository(ref.watch(supabaseClientProvider));
});

final userCertificatesProvider = FutureProvider<List<Certificate>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(certificateRepositoryProvider).fetchStudentCertificates(user.id);
});

final publicCertificateVerifierProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, code) async {
  return ref.watch(certificateRepositoryProvider).verifyCertificateCode(code);
});
