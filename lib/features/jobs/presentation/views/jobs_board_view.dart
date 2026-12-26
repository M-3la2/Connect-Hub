import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/jobs/data/models/job_listing_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Transparent Startup Jobs Board with instant skill match % and 1-Click Verified Apply.
class JobsBoardView extends StatefulWidget {
  final UserModel currentUser;

  const JobsBoardView({super.key, required this.currentUser});

  @override
  State<JobsBoardView> createState() => _JobsBoardViewState();
}

class _JobsBoardViewState extends State<JobsBoardView> {
  final _service = JobsBoardService();
  final _searchCtrl = TextEditingController();
  bool _remoteOnly = false;
  int _minMatch = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showPostJobModal() async {
    final companyCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final salaryCtrl = TextEditingController();
    final equityCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: 'Remote');
    final skillsCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool isRemote = true;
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
                'Post a Transparent Startup Role',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(controller: companyCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Company Name')),
              const SizedBox(height: 8),
              TextField(controller: roleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Role Title (e.g. Senior Flutter Engineer)')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: salaryCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Salary (e.g. \$90k-\$130k)'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: equityCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Equity (e.g. 0.2%-0.5%)'))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: locationCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Location'))),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Remote'),
                    selected: isRemote,
                    onSelected: (v) => setModalState(() => isRemote = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(controller: skillsCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Required Skills (comma-separated)')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 3, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Role summary')),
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
                          if (companyCtrl.text.trim().isEmpty || roleCtrl.text.trim().isEmpty) return;
                          setModalState(() => posting = true);
                          final skills = skillsCtrl.text
                              .split(',')
                              .map((s) => s.trim())
                              .where((s) => s.isNotEmpty)
                              .toList();
                          await _service.postJob(
                            JobListingModel(
                              id: '',
                              posterUid: widget.currentUser.uid,
                              company: companyCtrl.text,
                              role: roleCtrl.text,
                              salaryRange: salaryCtrl.text.trim().isEmpty ? 'Competitive' : salaryCtrl.text,
                              equityRange: equityCtrl.text,
                              location: locationCtrl.text,
                              isRemote: isRemote,
                              description: descCtrl.text,
                              requiredSkills: skills,
                            ),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Publishing...' : 'Publish Role', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('Startup Jobs Board', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showPostJobModal,
        icon: const Icon(Icons.add_business_rounded, size: 18),
        label: const Text('Post Role', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<JobListingModel>>(
        stream: _service.streamJobs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allJobs = snapshot.data ?? const [];
          final query = _searchCtrl.text.trim().toLowerCase();
          final jobs = allJobs.where((job) {
            if (_remoteOnly && !job.isRemote) return false;
            if (_minMatch > 0 && job.computeMatchPercent(widget.currentUser.skills) < _minMatch) {
              return false;
            }
            if (query.isNotEmpty) {
              final blob = '${job.role} ${job.company} ${job.requiredSkills.join(' ')} ${job.location}'.toLowerCase();
              if (!blob.contains(query)) return false;
            }
            return true;
          }).toList();

          return Column(
            children: [
              // ── Smart Multi-Facet Filters (Hiring.cafe-style) ─────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Filter by role, company, or tech stack...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 18),
                        filled: true,
                        fillColor: AppColors.card,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Remote Only'),
                            selected: _remoteOnly,
                            onSelected: (v) => setState(() => _remoteOnly = v),
                          ),
                          const SizedBox(width: 8),
                          for (final threshold in [0, 50, 75])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(threshold == 0 ? 'All Matches' : '$threshold%+ Match'),
                                selected: _minMatch == threshold,
                                onSelected: (_) => setState(() => _minMatch = threshold),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: jobs.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Text(
                            allJobs.isEmpty
                                ? 'No startup roles posted yet.\nPost a role with transparent salary & equity to attract verified builders!'
                                : 'No roles match your active filters.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                        itemCount: jobs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
              final job = jobs[index];
              final match = job.computeMatchPercent(widget.currentUser.skills);
              final applied = job.hasApplied(widget.currentUser.uid);
              final matchColor = match >= 70
                  ? const Color(0xFF10B981)
                  : (match >= 45 ? const Color(0xFFF59E0B) : kPortfolioTextMuted);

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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.role, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                              Text(
                                '${job.company} • ${job.location}${job.isRemote ? ' (Remote)' : ''}',
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: matchColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: matchColor.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            '$match% Match',
                            style: TextStyle(color: matchColor, fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _pill(job.salaryRange, const Color(0xFF10B981)),
                        if (job.equityRange != null && job.equityRange!.isNotEmpty)
                          _pill('Equity: ${job.equityRange!}', const Color(0xFF6366F1)),
                        ...job.requiredSkills.take(4).map((s) => _pill(s, kPortfolioAccent)),
                      ],
                    ),
                    if (job.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(job.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: applied ? AppColors.surfaceVariant : kPortfolioAccent,
                          foregroundColor: applied
                              ? kPortfolioTextSecondary
                              : (AppColors.isDark ? const Color(0xFF141210) : Colors.white),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: applied
                            ? null
                            : () async {
                                await _service.applyWithVerifiedPortfolio(
                                  jobId: job.id,
                                  applicantUid: widget.currentUser.uid,
                                  applicantName: widget.currentUser.name,
                                  applicantEmail: widget.currentUser.email,
                                  portfolioUrl: widget.currentUser.websiteUrl,
                                  matchPercent: match,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Applied to ${job.company} with your verified portfolio!')),
                                  );
                                }
                              },
                        icon: Icon(applied ? Icons.check_circle_rounded : Icons.bolt_rounded, size: 17),
                        label: Text(
                          applied ? 'Applied with Verified Portfolio' : '1-Click Apply with Verified Portfolio',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600)),
    );
  }
}
