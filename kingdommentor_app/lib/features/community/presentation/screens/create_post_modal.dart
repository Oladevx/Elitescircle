import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/community/models/community_post.dart';
import 'package:kingdommentor_app/features/community/providers/community_provider.dart';

class CreatePostModal extends ConsumerStatefulWidget {
  final String programId;

  const CreatePostModal({super.key, required this.programId});

  @override
  ConsumerState<CreatePostModal> createState() => _CreatePostModalState();
}

class _CreatePostModalState extends ConsumerState<CreatePostModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _fileUrlController = TextEditingController();

  PostType _selectedType = PostType.discussion;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _fileUrlController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    setState(() => _isPublishing = true);

    try {
      final repo = ref.read(communityRepositoryProvider);
      await repo.createPost(
        programId: widget.programId,
        authorId: currentUser.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        postType: _selectedType,
        fileUrl: _fileUrlController.text.trim().isEmpty ? null : _fileUrlController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post published to cohort feed!'), backgroundColor: AppTheme.successGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to publish post: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 550),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create Community Post', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
              const SizedBox(height: 16),
              DropdownButtonFormField<PostType>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Post Type'),
                dropdownColor: AppTheme.cardNavy,
                items: PostType.values.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type.displayName));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title / Subject'),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Title required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Share your discussion, prayer request, or testimony...'),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Content required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fileUrlController,
                decoration: const InputDecoration(labelText: 'Attachment File URL (Optional)', hintText: 'Paste presigned URL'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isPublishing ? null : _submitPost,
                child: _isPublishing
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text('Publish Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
