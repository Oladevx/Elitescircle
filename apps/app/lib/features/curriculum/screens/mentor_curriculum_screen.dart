import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

class MentorCurriculumScreen extends StatefulWidget {
  const MentorCurriculumScreen({super.key});

  @override
  State<MentorCurriculumScreen> createState() => _MentorCurriculumScreenState();
}

class _MentorCurriculumScreenState extends State<MentorCurriculumScreen> {
  List<Map<String, dynamic>> _modules = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      // Canonical table is `curriculum_modules`; fall back to `modules`.
      List rows;
      try {
        rows = await Supabase.instance.client
            .from('curriculum_modules')
            .select('*')
            .order('created_at', ascending: false)
            .limit(100) as List;
      } catch (_) {
        rows = await Supabase.instance.client
            .from('modules')
            .select('*')
            .order('created_at', ascending: false)
            .limit(100) as List;
      }
      if (!mounted) return;
      setState(() {
        _modules = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _addModule() async {
    final titleCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Module'),
        content: TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Module title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ECButton(label: 'Create', size: ECButtonSize.small, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok != true || titleCtrl.text.trim().isEmpty) return;
    try {
      try {
        await Supabase.instance.client.from('curriculum_modules').insert({
          'title': titleCtrl.text.trim(),
          'status': 'draft',
        });
      } catch (_) {
        await Supabase.instance.client.from('modules').insert({
          'title': titleCtrl.text.trim(),
          'status': 'draft',
        });
      }
      _load();
      if (mounted) {
        ECSnackbar.show(context, message: 'Module created!', type: ECSnackbarType.success);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Create failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget listBody;
    if (_isLoading) {
      listBody = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      listBody = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading modules: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (_modules.isEmpty) {
      listBody = ECEmptyState(
        title: 'No Modules Added Yet',
        message:
            'Create your first curriculum module to organize video teachings, reading guides, and study exercises.',
        actionLabel: '+ Add First Module',
        onAction: _addModule,
      );
    } else {
      listBody = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _modules.length,
          itemBuilder: (context, i) {
            final m = _modules[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: (m['title'] ?? 'Module') as String,
                subtitle: '${m['status'] ?? 'draft'}',
                child: Text((m['description'] ?? '') as String,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Curriculum & Content Management'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Program Modules & Lessons',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          const Text('Publish video lectures, PDF guides, assignments, and trigger AI study companion generation.'),
                        ],
                      ),
                    ),
                    ECButton(label: 'Add Module', icon: Icons.add, onPressed: _addModule),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                listBody,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
