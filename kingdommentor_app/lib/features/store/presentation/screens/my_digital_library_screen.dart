import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/store/providers/store_provider.dart';
import 'package:go_router/go_router.dart';

class MyDigitalLibraryScreen extends ConsumerWidget {
  const MyDigitalLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryAsync = ref.watch(userDigitalLibraryProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Digital Library'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/store'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Purchased Resources', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Access your eBooks, audio series, and study guides. Downloads are secured via 15-minute presigned URLs.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),

                libraryAsync.when(
                  data: (purchases) {
                    if (purchases.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const Icon(Icons.library_books, size: 64, color: AppTheme.textMuted),
                              const SizedBox(height: 16),
                              const Text('Your digital library is empty.'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => context.go('/store'),
                                child: const Text('Browse Store Catalog'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: purchases.length,
                      itemBuilder: (context, index) {
                        final item = purchases[index];
                        final product = item.product;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: AppTheme.primaryGold, child: Icon(Icons.file_download, color: Colors.black)),
                            title: Text(product?.title ?? 'Digital Product', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Downloaded: ${item.downloadCount} / ${item.maxDownloadsAllowed} times · Purchased: ${item.purchasedAt.toIso8601String().split("T")[0]}'),
                            trailing: ElevatedButton.icon(
                              onPressed: item.downloadCount >= item.maxDownloadsAllowed
                                  ? null
                                  : () async {
                                      try {
                                        final repo = ref.read(storeRepositoryProvider);
                                        final res = await repo.getPresignedDownloadUrl(item.id, user!.id);
                                        final downloadUrl = res['downloadUrl'] as String;

                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Presigned R2 Download Link Issued! $downloadUrl'), backgroundColor: AppTheme.successGreen),
                                          );
                                          ref.refresh(userDigitalLibraryProvider);
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
                                          );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.cloud_download, size: 18),
                              label: Text(item.downloadCount >= item.maxDownloadsAllowed ? 'Limit Reached' : 'Download File'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading library: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
