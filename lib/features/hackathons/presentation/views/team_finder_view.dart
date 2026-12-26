import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/hackathons/data/models/team_finder_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Hackathon & Co-Founder Team Finder screen.
class TeamFinderView extends StatefulWidget {
  final UserModel currentUser;

  const TeamFinderView({super.key, required this.currentUser});

  @override
  State<TeamFinderView> createState() => _TeamFinderViewState();
}

class _TeamFinderViewState extends State<TeamFinderView> {
  final _service = TeamFinderService();

  Future<void> _showCreateModal() async {
    final titleCtrl = TextEditingController();
    final eventCtrl = TextEditingController(text: 'Weekend AI Hackathon');
    final rolesCtrl = TextEditingController(text: 'UI Designer, AI Engineer');
    final stackCtrl = TextEditingController(text: 'Flutter, FastAPI, Firebase');
    final descCtrl = TextEditingController();
    bool posting = false;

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
                'Find Teammates / Co-Founders',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Project Idea / Pitch')),
              const SizedBox(height: 8),
              TextField(controller: eventCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Hackathon or Goal (e.g. YC MVP, Global AI Hack)')),
              const SizedBox(height: 8),
              TextField(controller: rolesCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Roles Needed (comma-separated)')),
              const SizedBox(height: 8),
              TextField(controller: stackCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Tech Stack (comma-separated)')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 3, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Short description of what you are building')),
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
                  onPressed: posting
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty) return;
                          setModalState(() => posting = true);
                          await _service.createPost(
                            TeamFinderPostModel(
                              id: '',
                              creatorUid: widget.currentUser.uid,
                              creatorName: widget.currentUser.name,
                              title: titleCtrl.text,
                              eventOrGoal: eventCtrl.text,
                              description: descCtrl.text,
                              rolesNeeded: rolesCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                              techStack: stackCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                              interestedUids: [widget.currentUser.uid],
                            ),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Posting...' : 'Post Team Call', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        title: const Text('Hackathon & Team Finder', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showCreateModal,
        icon: const Icon(Icons.group_add_rounded, size: 18),
        label: const Text('Find Team', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<TeamFinderPostModel>>(
        stream: _service.streamPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data ?? const [];
          if (posts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No open team calls yet.\nPost your hackathon or startup MVP idea to recruit teammates!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: posts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final post = posts[index];
              final joined = post.isInterested(widget.currentUser.uid);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: kPortfolioAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            post.eventOrGoal,
                            style: TextStyle(color: kPortfolioAccent, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${post.interestedUids.length} builder(s)',
                          style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(post.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                    Text('by ${post.creatorName}', style: TextStyle(color: kPortfolioTextMuted, fontSize: 12)),
                    if (post.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(post.description, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.45)),
                    ],
                    if (post.rolesNeeded.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: post.rolesNeeded.map((r) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('Need: $r', style: const TextStyle(color: Color(0xFF6366F1), fontSize: 11.5, fontWeight: FontWeight.w700)),
                            )).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: joined ? const Color(0xFF10B981) : kPortfolioAccent,
                          side: BorderSide(color: joined ? const Color(0xFF10B981) : kPortfolioAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _service.toggleInterest(
                          postId: post.id,
                          uid: widget.currentUser.uid,
                          currentlyInterested: joined,
                        ),
                        icon: Icon(joined ? Icons.check_rounded : Icons.handshake_outlined, size: 17),
                        label: Text(joined ? 'Requested to Join' : 'Request to Join Team'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
