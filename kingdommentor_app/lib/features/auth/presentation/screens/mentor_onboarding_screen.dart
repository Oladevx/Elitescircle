import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';
import 'package:go_router/go_router.dart';

class MentorOnboardingScreen extends ConsumerStatefulWidget {
  const MentorOnboardingScreen({super.key});

  @override
  ConsumerState<MentorOnboardingScreen> createState() => _MentorOnboardingScreenState();
}

class _MentorOnboardingScreenState extends ConsumerState<MentorOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _ministryNameController = TextEditingController();
  final _biographyController = TextEditingController();
  final _yearsInMinistryController = TextEditingController(text: '5');
  final _websiteController = TextEditingController();
  final _idDocUrlController = TextEditingController();
  final _recDocUrlController = TextEditingController();
  
  MentorTitle _selectedPrimaryTitle = MentorTitle.pastor;
  bool _statementOfFaithAccepted = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _ministryNameController.dispose();
    _biographyController.dispose();
    _yearsInMinistryController.dispose();
    _websiteController.dispose();
    _idDocUrlController.dispose();
    _recDocUrlController.dispose();
    super.dispose();
  }

  void _fillSampleData() {
    setState(() {
      _ministryNameController.text = 'Grace & Power Ministries';
      _biographyController.text = 'Dedicated to apostolic teaching, spiritual warfare, and raising transformational leaders across the nations.';
      _yearsInMinistryController.text = '7';
      _websiteController.text = 'https://graceandpower.org';
      _idDocUrlController.text = 'https://storage.elitescircle.com/verification-id.pdf';
      _statementOfFaithAccepted = true;
    });
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_statementOfFaithAccepted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must accept the Statement of Faith to apply.'),
          backgroundColor: AppTheme.warningAmber,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(bottom: 70, left: 16, right: 16),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.submitMentorApplication(
        ministryName: _ministryNameController.text.trim(),
        primaryTitle: _selectedPrimaryTitle,
        biography: _biographyController.text.trim(),
        yearsInMinistry: int.parse(_yearsInMinistryController.text.trim()),
        socialLinks: {'website': _websiteController.text.trim()},
        idDocumentUrl: _idDocUrlController.text.trim().isEmpty 
            ? 'https://storage.elitescircle.com/mock-id-doc.pdf' 
            : _idDocUrlController.text.trim(),
        recommendationLetterUrl: _recDocUrlController.text.trim().isEmpty 
            ? null 
            : _recDocUrlController.text.trim(),
        ministryWebsite: _websiteController.text.trim(),
      );

      ref.invalidate(currentMentorProfileProvider);
      ref.invalidate(currentUserProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted successfully! Your profile is now under review.'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(bottom: 70, left: 16, right: 16),
          ),
        );
        context.go('/profile');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submission failed: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply as Mentor'),
        actions: [
          TextButton.icon(
            onPressed: _fillSampleData,
            icon: const Icon(Icons.auto_fix_high, color: AppTheme.primaryGold, size: 16),
            label: Text('Auto-fill', style: GoogleFonts.outfit(color: AppTheme.primaryGold, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? 24 : 14),
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 500),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 32 : 18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Mentor Verification Application',
                        style: GoogleFonts.outfit(
                          fontSize: isDesktop ? 24 : 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Please provide details about your ministry calling and credentials.',
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _ministryNameController,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'Ministry / Organization Name',
                          prefixIcon: Icon(Icons.church, color: AppTheme.primaryGold, size: 20),
                        ),
                        validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<MentorTitle>(
                        value: _selectedPrimaryTitle,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'Primary Kingdom Title',
                          prefixIcon: Icon(Icons.stars, color: AppTheme.primaryGold, size: 20),
                        ),
                        dropdownColor: AppTheme.cardNavy,
                        items: MentorTitle.values.map((title) {
                          return DropdownMenuItem(
                            value: title,
                            child: Text(title.displayName, style: const TextStyle(color: AppTheme.textLight)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPrimaryTitle = val);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _yearsInMinistryController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'Years Active in Ministry',
                          prefixIcon: Icon(Icons.calendar_today, color: AppTheme.primaryGold, size: 20),
                        ),
                        validator: (val) => (val == null || int.tryParse(val) == null) ? 'Enter valid years' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _biographyController,
                        maxLines: 4,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'Ministry Biography & Calling',
                          hintText: 'Share your spiritual lineage, focus areas, and calling...',
                        ),
                        validator: (val) => (val == null || val.length < 15) ? 'Bio must be at least 15 characters' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _websiteController,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'Website / Social Link',
                          prefixIcon: Icon(Icons.language, color: AppTheme.primaryGold, size: 20),
                        ),
                        validator: (val) => (val == null || val.isEmpty) ? 'Link is required' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _idDocUrlController,
                        style: const TextStyle(color: AppTheme.textLight),
                        decoration: const InputDecoration(
                          labelText: 'ID / Verification Document Link',
                          prefixIcon: Icon(Icons.badge, color: AppTheme.primaryGold, size: 20),
                          hintText: 'Paste ID document URL (optional)',
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _statementOfFaithAccepted,
                            activeColor: AppTheme.primaryGold,
                            checkColor: Colors.black,
                            side: const BorderSide(color: AppTheme.textMuted),
                            onChanged: (val) {
                              setState(() => _statementOfFaithAccepted = val ?? false);
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                'I affirm the Apostles\' Creed, biblical authority, and Christian ethical standards.',
                                style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textLight, height: 1.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitApplication,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                              )
                            : const Text('Submit Application for Verification'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
