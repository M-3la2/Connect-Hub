import 'package:flutter/material.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import '../models/portfolio_view_data.dart';
import '../theme/web_portfolio_theme_preset.dart';

/// Floating "Ask My Portfolio" zero-hallucination AI assistant button & modal
/// embedded on public web portfolios for recruiters and visitors.
class AskPortfolioFab extends StatelessWidget {
  final PortfolioViewData data;
  final WebPortfolioPalette palette;
  final ConnectHubAiClient? aiClient;

  const AskPortfolioFab({
    super.key,
    required this.data,
    required this.palette,
    this.aiClient,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      backgroundColor: palette.accent,
      foregroundColor: palette.isDark ? const Color(0xFF090909) : Colors.white,
      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
      label: const Text('Ask AI', style: TextStyle(fontWeight: FontWeight.w700)),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (_) => AskPortfolioDialog(
            data: data,
            palette: palette,
            aiClient: aiClient ?? ConnectHubAiClient(),
          ),
        );
      },
    );
  }
}

class _QaMessage {
  final bool isUser;
  final String text;
  final List<String> facts;

  const _QaMessage({
    required this.isUser,
    required this.text,
    this.facts = const [],
  });
}

class AskPortfolioDialog extends StatefulWidget {
  final PortfolioViewData data;
  final WebPortfolioPalette palette;
  final ConnectHubAiClient aiClient;

  const AskPortfolioDialog({
    super.key,
    required this.data,
    required this.palette,
    required this.aiClient,
  });

  @override
  State<AskPortfolioDialog> createState() => _AskPortfolioDialogState();
}

class _AskPortfolioDialogState extends State<AskPortfolioDialog> {
  final _controller = TextEditingController();
  final List<_QaMessage> _messages = [];
  bool _loading = false;

  static const _starterQuestions = [
    'What are their top technical skills?',
    'Summarize their featured projects',
    'What work experience do they have?',
  ];

  Map<String, dynamic> _buildSnapshotMap() {
    return {
      'name': widget.data.user.name,
      'headline': widget.data.user.headline,
      'about': widget.data.user.about,
      'bio': widget.data.user.bio,
      'location': widget.data.user.location,
      'skills': widget.data.skills.map((s) => s.name).toList(),
      'projects': widget.data.projects.map((p) => p.toMap()).toList(),
      'experience': widget.data.experiences.map((e) => e.toMap()).toList(),
      'education': widget.data.educations.map((e) => e.toMap()).toList(),
      'certificates': widget.data.certificates.map((c) => c.toMap()).toList(),
    };
  }

  Future<void> _send(String rawQuestion) async {
    final question = rawQuestion.trim();
    if (question.isEmpty || _loading) return;

    _controller.clear();
    setState(() {
      _messages.add(_QaMessage(isUser: true, text: question));
      _loading = true;
    });

    final history = _messages
        .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'content': m.text})
        .toList();

    final answer = await widget.aiClient.askPortfolio(
      question: question,
      portfolioSnapshot: _buildSnapshotMap(),
      history: history,
    );

    if (mounted) {
      setState(() {
        _messages.add(
          _QaMessage(
            isUser: false,
            text: answer.answer,
            facts: answer.groundedFacts,
          ),
        );
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;

    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 580),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: p.accent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ask ${widget.data.user.name}\'s Portfolio',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Zero-hallucination AI grounded strictly in verified portfolio data',
                          style: TextStyle(color: p.textMuted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_messages.isEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _starterQuestions.map((q) {
                    return ActionChip(
                      label: Text(q),
                      backgroundColor: p.card,
                      side: BorderSide(color: p.border),
                      labelStyle: TextStyle(color: p.textPrimary, fontSize: 12),
                      onPressed: () => _send(q),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: ListView.builder(
                  itemCount: _messages.length + (_loading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_loading && index == _messages.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Checking verified portfolio...',
                          style: TextStyle(color: p.textMuted, fontSize: 12.5),
                        ),
                      );
                    }
                    final msg = _messages[index];
                    return Align(
                      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 400),
                        decoration: BoxDecoration(
                          color: msg.isUser ? p.accent.withValues(alpha: 0.16) : p.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: msg.isUser ? p.accent.withValues(alpha: 0.4) : p.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(color: p.textPrimary, fontSize: 13.5, height: 1.45),
                            ),
                            if (msg.facts.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: msg.facts.take(3).map((fact) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: p.background,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: p.border),
                                    ),
                                    child: Text(
                                      fact,
                                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                                    ),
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'Ask about skills, projects, or experience...',
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
                        filled: true,
                        fillColor: p.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: p.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: p.isDark ? const Color(0xFF090909) : Colors.white,
                    ),
                    onPressed: _loading ? null : () => _send(_controller.text),
                    icon: const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
