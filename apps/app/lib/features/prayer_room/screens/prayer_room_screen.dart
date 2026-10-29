import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/moderation/widgets/report_dialog.dart';
import 'package:elites_circle_app/features/prayer_room/models/prayer_request.dart';
import 'package:elites_circle_app/features/prayer_room/models/prayer_response.dart';
import 'package:elites_circle_app/features/prayer_room/repositories/prayer_room_repository.dart';
import 'package:elites_circle_app/features/prayer_room/widgets/create_prayer_dialog.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

final prayerRequestsProvider = FutureProvider<List<PrayerRequest>>((ref) async {
  final repo = PrayerRoomRepository();
  return repo.fetchPrayerRequests();
});

final prayerResponsesProvider = FutureProvider.family<List<PrayerResponse>, String>((ref, requestId) async {
  final repo = PrayerRoomRepository();
  return repo.fetchResponses(requestId);
});

/// Premium 2026 Global Prayer Room Screen — Royal Purple & Kingdom Gold.
class PrayerRoomScreen extends ConsumerStatefulWidget {
  const PrayerRoomScreen({super.key});

  @override
  ConsumerState<PrayerRoomScreen> createState() => _PrayerRoomScreenState();
}

class _PrayerRoomScreenState extends ConsumerState<PrayerRoomScreen> {
  final Set<String> _prayedRequestIds = {};

  void _openCreateDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreatePrayerDialog(),
    );
    if (result == true) {
      ref.invalidate(prayerRequestsProvider);
    }
  }

  void _showResponsesModal(PrayerRequest request, String userRole) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) =>
            _PrayerResponsesSheet(request: request, userRole: userRole, scrollController: scrollController),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final requestsAsync = ref.watch(prayerRequestsProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final userRole = authState is Authenticated ? authState.role : 'student';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        backgroundColor: primary,
        icon: const Icon(Icons.volunteer_activism_rounded, color: Colors.white),
        label: Text('Submit Request', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: Colors.white)),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.25 : 0.08),
                      const Color(0xFFB45309).withValues(alpha: isDark ? 0.12 : 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(gradient: AppGradients.royalPurple, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Global Prayer Room', style: GoogleFonts.fraunces(fontSize: 17, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                          const SizedBox(height: 2),
                          Text('Share prayer intents with optional anonymity. Verified mentors and fellow believers stand with you in agreement.',
                            style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Requests list
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: requestsAsync.when(
              data: (requests) {
                if (requests.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text('No prayer requests posted yet. Be the first to share!',
                          style: GoogleFonts.manrope(fontSize: 14, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final req = requests[index];
                      final hasPrayed = _prayedRequestIds.contains(req.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: req.isAnonymous
                                      ? const Color(0xFF7C3AED).withValues(alpha: 0.2)
                                      : primary.withValues(alpha: 0.15),
                                  child: Icon(
                                    req.isAnonymous ? Icons.lock_outline_rounded : Icons.person_rounded,
                                    size: 14,
                                    color: req.isAnonymous ? const Color(0xFF7C3AED) : primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(req.authorName, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                                if (req.isAnonymous) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text('ANONYMOUS', style: GoogleFonts.manrope(fontSize: 9, fontWeight: FontWeight.w700, color: const Color(0xFF7C3AED))),
                                  ),
                                ],
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.flag_outlined, size: 16, color: Color(0xFFEF4444)),
                                  tooltip: 'Report Request',
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => ReportDialog(targetType: 'discussion', targetId: req.id),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(req.title, style: GoogleFonts.fraunces(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            const SizedBox(height: 4),
                            Text(req.body, style: GoogleFonts.manrope(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                            const SizedBox(height: 14),

                            // Action buttons
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final newlyPrayed = !hasPrayed;
                                    setState(() {
                                      if (hasPrayed) {
                                        _prayedRequestIds.remove(req.id);
                                      } else {
                                        _prayedRequestIds.add(req.id);
                                      }
                                    });
                                    if (newlyPrayed) {
                                      ECSnackbar.show(context, message: '🙏 You stood in prayer for this request!', type: ECSnackbarType.success);
                                      try {
                                        await PrayerRoomRepository().createPrayerResponse(
                                          requestId: req.id,
                                          body: '🙏 Standing with you in prayer and agreement!',
                                        );
                                        ref.invalidate(prayerRequestsProvider);
                                      } catch (_) {}
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: hasPrayed ? AppTheme.secondaryDark.withValues(alpha: 0.15) : (isDark ? const Color(0xFF1E1A2E) : const Color(0xFFF1F5F9)),
                                      borderRadius: BorderRadius.circular(AppRadius.full),
                                      border: Border.all(color: hasPrayed ? AppTheme.secondaryDark : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(hasPrayed ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                          size: 15, color: hasPrayed ? AppTheme.secondaryDark : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                                        const SizedBox(width: 6),
                                        Text(hasPrayed ? 'Praying Along' : 'Pray Along',
                                          style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600,
                                            color: hasPrayed ? AppTheme.secondaryDark : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                TextButton.icon(
                                  onPressed: () => _showResponsesModal(req, userRole),
                                  icon: Icon(Icons.forum_outlined, size: 15, color: primary),
                                  label: Text('${req.responseCount} Responses', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600, color: primary)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: requests.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerResponsesSheet extends ConsumerStatefulWidget {
  const _PrayerResponsesSheet({required this.request, required this.userRole, this.scrollController});
  final PrayerRequest request;
  final String userRole;
  final ScrollController? scrollController;

  @override
  ConsumerState<_PrayerResponsesSheet> createState() => _PrayerResponsesSheetState();
}

class _PrayerResponsesSheetState extends ConsumerState<_PrayerResponsesSheet> {
  final _commentController = TextEditingController();
  final _repo = PrayerRoomRepository();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _postResponse() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSubmitting = true);
    await _repo.createPrayerResponse(requestId: widget.request.id, body: text);
    if (mounted) {
      _commentController.clear();
      setState(() => _isSubmitting = false);
      ref.invalidate(prayerResponsesProvider(widget.request.id));
      ECSnackbar.show(context, message: 'Response added in agreement!', type: ECSnackbarType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final responsesAsync = ref.watch(prayerResponsesProvider(widget.request.id));

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF120E22) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text(widget.request.title, style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 4),
          Text('Responses & Words of Encouragement', style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          const Divider(height: 24),
          Expanded(
            child: responsesAsync.when(
              data: (responses) {
                if (responses.isEmpty) {
                  return Center(child: Text('No responses yet. Write a word of faith!', style: GoogleFonts.manrope(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)));
                }
                return ListView.builder(
                  controller: widget.scrollController,
                  itemCount: responses.length,
                  itemBuilder: (context, i) {
                    final r = responses[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(r.mentorName, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(4)),
                                child: Text('MENTOR', style: GoogleFonts.manrope(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(r.body, style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ECTextField(
                  controller: _commentController,
                  hint: 'Write a word of encouragement...',
                  onFieldSubmitted: (_) => _postResponse(),
                ),
              ),
              const SizedBox(width: 8),
              ECButton(
                label: 'Post',
                isLoading: _isSubmitting,
                onPressed: _postResponse,
                size: ECButtonSize.small,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
