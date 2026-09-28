import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/features/digital_store/models/digital_product.dart';
import 'package:elites_circle_app/features/digital_store/repositories/digital_store_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

final storeCatalogProvider = FutureProvider<List<DigitalProduct>>((ref) async {
  final repo = DigitalStoreRepository();
  return repo.fetchCatalog();
});

final purchasedProductsProvider =
    FutureProvider<List<DigitalProduct>>((ref) async {
  final repo = DigitalStoreRepository();
  return repo.fetchPurchasedProducts();
});

class DigitalStoreCatalogScreen extends ConsumerStatefulWidget {
  const DigitalStoreCatalogScreen({super.key});

  @override
  ConsumerState<DigitalStoreCatalogScreen> createState() =>
      _DigitalStoreCatalogScreenState();
}

class _DigitalStoreCatalogScreenState
    extends ConsumerState<DigitalStoreCatalogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'all';
  bool _isPurchasing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _purchaseProduct(DigitalProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Purchase ${product.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Price: ${product.formattedPrice}'),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              '🔒 Permanent Entitlement: Once purchased, you gain lifetime access to download and stream this file anytime.',
              style: TextStyle(fontSize: 12, color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ECButton(
            label: 'Confirm Purchase (${product.formattedPrice})',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isPurchasing = true);
      try {
        final repo = DigitalStoreRepository();
        await repo.purchaseProduct(product.id);
        ref.invalidate(purchasedProductsProvider);
        if (mounted) {
          ECSnackbar.show(
            context,
            message:
                '🎉 Purchase complete! Permanent lifetime access added to your library.',
          );
        }
      } catch (e) {
        if (mounted) {
          ECSnackbar.show(context,
              message: 'Purchase failed: $e', type: ECSnackbarType.error);
        }
      } finally {
        if (mounted) setState(() => _isPurchasing = false);
      }
    }
  }

  Future<void> _downloadProduct(DigitalProduct product) async {
    try {
      final repo = DigitalStoreRepository();
      final signedUrl = await repo.fetchSignedDownloadUrl(product.id);
      final uri = tryParseUri(signedUrl);
      if (uri == null) {
        if (mounted) {
          ECSnackbar.show(context,
              message: 'Invalid download link.', type: ECSnackbarType.error);
        }
        return;
      }
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok && mounted) {
          ECSnackbar.show(context,
              message: 'Could not open download.', type: ECSnackbarType.error);
        } else if (mounted) {
          ECSnackbar.show(context,
              message: 'Download started — lifetime access verified.',
              type: ECSnackbarType.success);
        }
      } catch (e) {
        if (mounted) {
          ECSnackbar.show(context,
              message: 'Download failed: $e', type: ECSnackbarType.error);
        }
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: e.toString(), type: ECSnackbarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(storeCatalogProvider);
    final purchasedAsync = ref.watch(purchasedProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Standalone Digital Store'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Store Catalog', icon: Icon(Icons.storefront_rounded)),
            Tab(
                text: 'My Purchased Library',
                icon: Icon(Icons.library_books_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Storefront Catalog
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shopping_bag_rounded,
                        size: 28, color: Colors.blue),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Digital Resources & Books',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Standalone digital goods published by mentors. Purchased items include permanent lifetime re-download rights.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Products'),
                        selected: _selectedCategory == 'all',
                        onSelected: (sel) =>
                            setState(() => _selectedCategory = 'all'),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('Books'),
                        selected: _selectedCategory == 'book',
                        onSelected: (sel) =>
                            setState(() => _selectedCategory = 'book'),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('Sermons'),
                        selected: _selectedCategory == 'sermon',
                        onSelected: (sel) =>
                            setState(() => _selectedCategory = 'sermon'),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('Templates'),
                        selected: _selectedCategory == 'template',
                        onSelected: (sel) =>
                            setState(() => _selectedCategory = 'template'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                catalogAsync.when(
                  data: (products) {
                    final filtered = _selectedCategory == 'all'
                        ? products
                        : products
                            .where((p) => p.productType == _selectedCategory)
                            .toList();

                    if (filtered.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child:
                            Text('No digital products found in this category.'),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final p = filtered[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        p.typeLabel,
                                        style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      p.formattedPrice,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  p.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(p.description),
                                const SizedBox(height: AppSpacing.md),
                                ECButton(
                                  label: 'Buy Now (${p.formattedPrice})',
                                  isLoading: _isPurchasing,
                                  onPressed: () => _purchaseProduct(p),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading catalog: $err'),
                ),
              ],
            ),
          ),

          // Tab 2: Permanent Purchased Library
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_rounded,
                        size: 28, color: Colors.green),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Permanent Entitlement Vault',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                    'All items purchased here remain permanently downloadable lifetime.'),
                const SizedBox(height: AppSpacing.lg),
                purchasedAsync.when(
                  data: (products) {
                    if (products.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                            'No purchased digital products in your library yet.'),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: products.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: Colors.green.shade400,
                              width: 1.5,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green.shade100,
                              child: const Icon(Icons.download_done_rounded,
                                  color: Colors.green),
                            ),
                            title: Text(p.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: const Text(
                                'Permanent Lifetime License • Cloudflare R2 Stream'),
                            trailing: IconButton(
                              icon: const Icon(Icons.cloud_download_rounded,
                                  color: Colors.purple),
                              onPressed: () => _downloadProduct(p),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading library: $err'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
