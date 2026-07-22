import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/ai/models/ai_message.dart';
import 'package:kingdommentor_app/features/ai/providers/ai_provider.dart';
import 'package:go_router/go_router.dart';

class DiscipleAssistantChatScreen extends ConsumerStatefulWidget {
  const DiscipleAssistantChatScreen({super.key});

  @override
  ConsumerState<DiscipleAssistantChatScreen> createState() => _DiscipleAssistantChatScreenState();
}

class _DiscipleAssistantChatScreenState extends ConsumerState<DiscipleAssistantChatScreen> {
  final _inputController = TextEditingController();
  final List<AiMessage> _messages = [];
  bool _isThinking = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final userMsg = AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderRole: 'user',
      content: text,
      scriptureCitations: [],
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _inputController.clear();
      _isThinking = true;
    });

    try {
      final repo = ref.read(aiRepositoryProvider);
      final aiMsg = await repo.askDiscipleAssistant(text);
      if (mounted) {
        setState(() {
          _messages.add(aiMsg);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI Assistant error: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isThinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Disciple Assistant'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/discovery'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.saved_search),
            tooltip: 'Sermon Semantic Search',
            onPressed: () => context.go('/ai/search'),
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: isDesktop ? 850 : 500),
          child: Column(
            children: [
              // Header Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: AppTheme.surfaceNavy,
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.primaryGold, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kingdom AI Assistant is anchored in Scripture. Citations are verified.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ),
                  ],
                ),
              ),

              // Chat Messages Stream
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.psychology, size: 72, color: AppTheme.primaryGold),
                            const SizedBox(height: 16),
                            Text('Spiritual Guidance Chatbot', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            const Text('Ask any discipleship, theological, or prayer question.', style: TextStyle(color: AppTheme.textMuted)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isUser = msg.senderRole == 'user';

                          return Align(
                            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              constraints: const BoxConstraints(maxWidth: 600),
                              decoration: BoxDecoration(
                                color: isUser ? AppTheme.surfaceNavy : AppTheme.cardNavy,
                                borderRadius: BorderRadius.circular(16),
                                border: isUser ? Border.all(color: AppTheme.primaryGold.withOpacity(0.3)) : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(isUser ? Icons.person : Icons.auto_awesome, size: 16, color: isUser ? AppTheme.textMuted : AppTheme.primaryGold),
                                      const SizedBox(width: 6),
                                      Text(isUser ? 'You' : 'Kingdom AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isUser ? AppTheme.textMuted : AppTheme.primaryGold)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(msg.content, style: GoogleFonts.inter(height: 1.5, color: AppTheme.textLight)),
                                  if (msg.scriptureCitations.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: msg.scriptureCitations.map((cite) {
                                        return Chip(
                                          backgroundColor: AppTheme.surfaceNavy,
                                          label: Text(cite, style: const TextStyle(color: AppTheme.primaryGold, fontSize: 11, fontWeight: FontWeight.bold)),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              if (_isThinking) ...[
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold)),
                      SizedBox(width: 12),
                      Text('Searching Scripture & Thinking...', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    ],
                  ),
                ),
              ],

              // Input Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: AppTheme.cardNavy,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        decoration: const InputDecoration(
                          hintText: 'Ask a discipleship question...',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send, color: AppTheme.primaryGold),
                      onPressed: _sendMessage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
