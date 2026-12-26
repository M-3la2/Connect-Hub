import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/squads/data/models/squad_model.dart';

/// Topic Squads directory & live community discussions screen.
class SquadsView extends StatefulWidget {
  final UserModel currentUser;

  const SquadsView({super.key, required this.currentUser});

  @override
  State<SquadsView> createState() => _SquadsViewState();
}

class _SquadsViewState extends State<SquadsView> {
  final _service = SquadsService();

  Future<void> _showCreateSquadModal() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Flutter & Mobile';
    bool creating = false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                'Create a Topic Squad',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ['Flutter & Mobile', 'AI & LLMs', 'Backend', 'UI/UX', 'Founders']
                    .map((cat) => ChoiceChip(
                          label: Text(cat),
                          selected: cat == category,
                          onSelected: (_) => setModalState(() => category = cat),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'Squad Name (e.g. #FlutterDevs)',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'What will builders share and discuss here?',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: creating
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;
                          setModalState(() => creating = true);
                          await _service.createSquad(
                            name: nameCtrl.text,
                            description: descCtrl.text,
                            category: category,
                            creatorUid: widget.currentUser.uid,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(creating ? 'Creating...' : 'Create Squad', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSquadFeed(SquadModel squad) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SquadDetailFeedView(
          squad: squad,
          currentUser: widget.currentUser,
          service: _service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Topic Squads', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showCreateSquadModal,
        icon: const Icon(Icons.groups_rounded, size: 18),
        label: const Text('New Squad', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<SquadModel>>(
        stream: _service.streamSquads(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final squads = snapshot.data ?? const [];
          if (squads.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No Squads created yet.\nStart the first #FlutterDevs or #AIEngineers community!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: squads.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final squad = squads[index];
              final joined = squad.isMember(widget.currentUser.uid);

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openSquadFeed(squad),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              squad.name,
                              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${squad.category} • ${squad.membersCount} member(s)',
                              style: TextStyle(color: kPortfolioAccent, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            if (squad.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                squad.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: joined ? kPortfolioTextSecondary : kPortfolioAccent,
                          side: BorderSide(color: joined ? AppColors.glassBorder : kPortfolioAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _service.toggleMembership(
                          squadId: squad.id,
                          uid: widget.currentUser.uid,
                          isCurrentlyMember: joined,
                        ),
                        child: Text(joined ? 'Joined' : 'Join'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SquadDetailFeedView extends StatefulWidget {
  final SquadModel squad;
  final UserModel currentUser;
  final SquadsService service;

  const _SquadDetailFeedView({
    required this.squad,
    required this.currentUser,
    required this.service,
  });

  @override
  State<_SquadDetailFeedView> createState() => _SquadDetailFeedViewState();
}

class _SquadDetailFeedViewState extends State<_SquadDetailFeedView> {
  final _postCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendPost() async {
    final text = _postCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _postCtrl.clear();
    await widget.service.addPost(
      squadId: widget.squad.id,
      authorUid: widget.currentUser.uid,
      authorName: widget.currentUser.name,
      content: text,
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(widget.squad.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<SquadPostModel>>(
              stream: widget.service.streamPosts(widget.squad.id),
              builder: (context, snapshot) {
                final posts = snapshot.data ?? const [];
                if (posts.isEmpty) {
                  return Center(
                    child: Text(
                      'Start the conversation in ${widget.squad.name}!',
                      style: TextStyle(color: kPortfolioTextMuted),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          const SizedBox(height: 6),
                          Text(post.content, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14, height: 1.45)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _postCtrl,
                      style: TextStyle(color: kPortfolioTextPrimary),
                      onSubmitted: (_) => _sendPost(),
                      decoration: InputDecoration(
                        hintText: 'Share a tip, question, or link...',
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: kPortfolioAccent),
                    onPressed: _sending ? null : _sendPost,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
