import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer skeleton primitive & pre-built card/list loading indicators.
class ECLoadingState extends StatelessWidget {
  const ECLoadingState({
    this.itemCount = 3,
    this.type = KMLoadingType.list,
    super.key,
  });

  final int itemCount;
  final KMLoadingType type;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case KMLoadingType.list:
        return ListView.builder(
          shrinkWrap: true,
          itemCount: itemCount,
          padding: const EdgeInsets.all(AppSpacing.md),
          itemBuilder: (context, index) => const KMShimmerListItem(),
        );
      case KMLoadingType.card:
        return GridView.builder(
          shrinkWrap: true,
          itemCount: itemCount,
          padding: const EdgeInsets.all(AppSpacing.md),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) => const KMShimmerCard(),
        );
      case KMLoadingType.detail:
        return const KMShimmerDetail();
    }
  }
}

enum KMLoadingType { list, card, detail }

/// Primitive shimmer wrapper
class KMShimmer extends StatelessWidget {
  const KMShimmer({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF2A2A2F) : const Color(0xFFE5E7EB),
      highlightColor: isDark ? const Color(0xFF3F3F47) : const Color(0xFFF3F4F6),
      child: child,
    );
  }
}

class KMShimmerListItem extends StatelessWidget {
  const KMShimmerListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return KMShimmer(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: 120,
                    height: 12,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KMShimmerCard extends StatelessWidget {
  const KMShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return KMShimmer(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        ),
      ),
    );
  }
}

class KMShimmerDetail extends StatelessWidget {
  const KMShimmerDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return KMShimmer(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: double.infinity, height: 200, color: Colors.white),
            const SizedBox(height: AppSpacing.md),
            Container(width: 200, height: 20, color: Colors.white),
            const SizedBox(height: AppSpacing.sm),
            Container(width: double.infinity, height: 14, color: Colors.white),
            const SizedBox(height: AppSpacing.xs),
            Container(width: 160, height: 14, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
