import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/articles/data/models/article_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Built-in Technical Blog & Newsletter screen (inspired by Hashnode & Substack).
class ArticlesView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const ArticlesView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<ArticlesView> createState() => _ArticlesViewState();
}

class _ArticlesViewState extends State<ArticlesView> {
  final _subEmailCtrl = TextEditingController();
  bool _subscribing = false;

  CollectionReference<Map<String, dynamic>> get _articlesCol => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('articles');

  CollectionReference<Map<String, dynamic>> get _subsCol => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('newsletter_subscribers');

  @override
  void dispose() {
    _subEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _showWriteArticleModal() async {
    final titleCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();
    final tagsCtrl = TextEditingController(text: 'Flutter, Architecture');
    final bodyCtrl = TextEditingController();
    bool publishing = false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Publish Engineering Article',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Article Title')),
              const SizedBox(height: 8),
              TextField(controller: summaryCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('One-sentence summary')),
              const SizedBox(height: 8),
              TextField(controller: tagsCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Tags (comma-separated)')),
              const SizedBox(height: 8),
              TextField(controller: bodyCtrl, maxLines: 6, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Write your article (Markdown supported)...')),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: publishing
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                          setModalState(() => publishing = true);
                          final article = ArticleModel(
                            id: '',
                            authorUid: widget.user.uid,
                            authorName: widget.user.name,
                            title: titleCtrl.text,
                            summary: summaryCtrl.text,
                            markdownBody: bodyCtrl.text,
                            tags: tagsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                          );
                          await _articlesCol.add(article.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(publishing ? 'Publishing...' : 'Publish Article', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _subscribe() async {
    final email = _subEmailCtrl.text.trim();
    if (!email.contains('@')) return;
    setState(() => _subscribing = true);
    try {
      await _subsCol.add({
        'email': email.toLowerCase(),
        'subscribedAt': FieldValue.serverTimestamp(),
      });
      _subEmailCtrl.clear();
      if (mounted) {
        setState(() => _subscribing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Subscribed to ${widget.user.name}\'s newsletter!')),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _subscribing = false);
    }
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('${widget.user.name}\'s Blog', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: widget.isCurrentUser
          ? FloatingActionButton.extended(
              backgroundColor: kPortfolioAccent,
              foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
              onPressed: _showWriteArticleModal,
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text('Write Article', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          // ── Newsletter Subscribe Box ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Engineering Newsletter',
                  style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Get notified when ${widget.user.name} publishes deep-dives and project breakdowns.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _subEmailCtrl,
                        style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                        decoration: _dec('you@domain.com'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPortfolioAccent,
                        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      ),
                      onPressed: _subscribing ? null : _subscribe,
                      child: Text(_subscribing ? '...' : 'Subscribe'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Articles List ───────────────────────────────────────────────
          StreamBuilder<QuerySnapshot>(
            stream: _articlesCol.orderBy('publishedAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
              }
              final docs = snapshot.data?.docs ?? const [];
              if (docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No articles published yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kPortfolioTextMuted, fontSize: 14),
                  ),
                );
              }
              final articles = docs.map(ArticleModel.fromDoc).toList();
              return Column(
                children: articles.map((a) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('${a.readMinutes} min read', style: TextStyle(color: kPortfolioAccent, fontSize: 11.5, fontWeight: FontWeight.w600)),
                          if (a.summary.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(a.summary, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                          ],
                          const SizedBox(height: 8),
                          Text(a.markdownBody, maxLines: 5, overflow: TextOverflow.ellipsis, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, height: 1.5)),
                        ],
                      ),
                    )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
