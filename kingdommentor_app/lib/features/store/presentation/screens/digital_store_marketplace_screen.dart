import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/shimmer_loading.dart';
import 'package:kingdommentor_app/features/store/models/digital_product.dart';
import 'package:kingdommentor_app/features/store/providers/store_provider.dart';
import 'package:go_router/go_router.dart';

class DigitalStoreMarketplaceScreen extends ConsumerWidget {
  const DigitalStoreMarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(digitalStoreProductsProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kingdom Digital Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_done),
            tooltip: 'My Digital Library',
            onPressed: () => context.go('/store/library'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Digital Resources & Teachings', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Equip your spiritual walk with eBooks, audio teachings, workbooks, and minister toolkits.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),

                productsAsync.when(
                  data: (products) {
                    if (products.isEmpty) {
                      return RichEmptyState(
                        icon: Icons.library_books_outlined,
                        title: 'Digital Resources Coming Soon',
                        subtitle: 'Our mentors are preparing eBooks, audio teachings, workbooks and ministry toolkits. Check back soon!',
                        ctaLabel: 'My Digital Library',
                        onCta: () => context.go('/store/library'),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isDesktop ? 3 : 1,
                        childAspectRatio: 0.82,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 160,
                                color: AppTheme.surfaceNavy,
                                width: double.infinity,
                                child: const Center(
                                  child: Icon(Icons.menu_book, size: 64, color: AppTheme.primaryGold),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Chip(
                                      backgroundColor: AppTheme.cardNavy,
                                      label: Text(product.productType.displayName, style: const TextStyle(color: AppTheme.primaryGold, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(product.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('\$${product.price.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.successGreen)),
                                        ElevatedButton(
                                          onPressed: () {
                                            context.go('/checkout', extra: {
                                              'programId': product.id,
                                              'price': product.price,
                                              'title': product.title,
                                            });
                                          },
                                          child: const Text('Buy Resource'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isDesktop ? 3 : 1,
                      childAspectRatio: 0.82,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: isDesktop ? 6 : 3,
                    itemBuilder: (_, __) => const ShimmerProgramCard(),
                  ),
                  error: (err, _) => RichEmptyState(
                    icon: Icons.wifi_off,
                    iconColor: AppTheme.errorRed,
                    title: 'Could Not Load Store',
                    subtitle: 'Please check your connection and try again.',
                    ctaLabel: 'Retry',
                    onCta: () => ref.invalidate(digitalStoreProductsProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
