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
  final _yearsInMinistryController = TextEditingController(text: '1');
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

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_statementOfFaithAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the Statement of Faith to apply.')),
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
            ? 'https://storage.kingdommentor.org/mock-id-doc.pdf' 
            : _idDocUrlController.text.trim(),
        recommendationLetterUrl: _recDocUrlController.text.trim().isEmpty 
            ? null 
            : _recDocUrlController.text.trim(),
        ministryWebsite: _websiteController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted successfully! Our Admin Team will review your profile.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        context.go('/profile');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submission failed: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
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
        title: const Text('Apply as a Kingdom Mentor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 500),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Mentor Verification Application',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please provide accurate details about your ministry calling and credentials.',
                        style: GoogleFonts.inter(color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _ministryNameController,
                        decoration: const InputDecoration(
                          labelText: 'Ministry / Organization Name',
                          prefixIcon: Icon(Icons.church, color: AppTheme.primaryGold),
                        ),
                        validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<MentorTitle>(
                        value: _selectedPrimaryTitle,
                        decoration: const InputDecoration(
                          labelText: 'Primary Kingdom Calling / Title',
                          prefixIcon: Icon(Icons.stars, color: AppTheme.primaryGold),
                        ),
                        dropdownColor: AppTheme.cardNavy,
                        items: MentorTitle.values.map((title) {
                          return DropdownMenuItem(
                            value: title,
                            child: Text(title.displayName),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPrimaryTitle = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _yearsInMinistryController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Years Active in Ministry',
                          prefixIcon: Icon(Icons.calendar_today, color: AppTheme.primaryGold),
                        ),
                        validator: (val) => (val == null || int.tryParse(val) == null) ? 'Enter valid years' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _biographyController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Ministry Biography & Calling',
                          hintText: 'Share your journey, spiritual lineage, and focus areas...',
                        ),
                        validator: (val) => (val == null || val.length < 20) ? 'Bio must be at least 20 chars' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _websiteController,
                        decoration: const InputDecoration(
                          labelText: 'Website / Official Social Link',
                          prefixIcon: Icon(Icons.language, color: AppTheme.primaryGold),
                        ),
                        validator: (val) => (val == null || val.isEmpty) ? 'Link is required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _idDocUrlController,
                        decoration: const InputDecoration(
                          labelText: 'ID / Government Verification Document URL',
                          prefixIcon: Icon(Icons.badge, color: AppTheme.primaryGold),
                          hintText: 'Paste presigned URL or leave blank for auto mock',
                        ),
                      ),
                      const SizedBox(height: 20),
                      CheckboxListTile(
                        value: _statementOfFaithAccepted,
                        activeColor: AppTheme.primaryGold,
                        title: const Text(
                          'I affirm the Apostles\' Creed, biblical authority, and Christian ethical standards.',
                          style: TextStyle(fontSize: 13, color: AppTheme.textLight),
                        ),
                        onChanged: (val) {
                          setState(() => _statementOfFaithAccepted = val ?? false);
                        },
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
