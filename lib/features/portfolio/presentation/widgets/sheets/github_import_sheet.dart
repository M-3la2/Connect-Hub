import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/services/github/github_import_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Bottom sheet allowing users to fetch their public GitHub repos and
/// import selected projects directly into their verified portfolio.
Future<void> showGitHubImportSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.82,
      child: _GitHubImportSheetBody(user: user, onShowSnack: onShowSnack),
    ),
  );
}

class _GitHubImportSheetBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _GitHubImportSheetBody({required this.user, required this.onShowSnack});

  @override
  State<_GitHubImportSheetBody> createState() => _GitHubImportSheetBodyState();
}

class _GitHubImportSheetBodyState extends State<_GitHubImportSheetBody> {
  late final TextEditingController _usernameController;
  final _service = GitHubImportService();

  bool _fetching = false;
  bool _importing = false;
  String? _error;
  List<GitHubRepoSummary> _repos = const [];
  final Set<String> _selectedUrls = <String>{};

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.user.githubUsername ?? '',
    );
    if (_usernameController.text.trim().isNotEmpty) {
      _fetchRepos();
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _fetchRepos() async {
    final input = _usernameController.text.trim();
    if (input.isEmpty) {
      setState(() => _error = 'Enter your GitHub username or profile URL.');
      return;
    }

    setState(() {
      _fetching = true;
      _error = null;
    });

    try {
      final repos = await _service.fetchRepositories(input);
      if (mounted) {
        setState(() {
          _repos = repos;
          _selectedUrls
            ..clear()
            ..addAll(repos.take(3).map((r) => r.htmlUrl));
          _fetching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _fetching = false;
          _error = 'Could not load GitHub repositories: $e';
        });
      }
    }
  }

  Future<void> _importSelected() async {
    final chosen = _repos.where((r) => _selectedUrls.contains(r.htmlUrl)).toList();
    if (chosen.isEmpty) return;

    setState(() => _importing = true);
    try {
      final count = await _service.importReposToPortfolio(
        uid: widget.user.uid,
        repos: chosen,
      );
      if (mounted) {
        Navigator.pop(context);
        widget.onShowSnack(
          count > 0
              ? 'Imported $count GitHub project(s) into your portfolio!'
              : 'All selected repositories were already in your portfolio.',
          isError: false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _importing = false);
        widget.onShowSnack('Import failed: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Import Projects from GitHub',
              style: TextStyle(
                color: kPortfolioTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sync live repositories, stars, and tech stacks directly into your portfolio.',
              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _usernameController,
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14),
                    onSubmitted: (_) => _fetchRepos(),
                    decoration: InputDecoration(
                      hintText: 'GitHub username (e.g. torvalds)',
                      hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                      filled: true,
                      fillColor: AppColors.card,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.glassBorder),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _fetching ? null : _fetchRepos,
                  child: Text(_fetching ? '...' : 'Fetch', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12.5)),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: _fetching
                  ? const Center(child: CircularProgressIndicator())
                  : _repos.isEmpty
                      ? Center(
                          child: Text(
                            'Enter a GitHub username to browse public repositories.',
                            style: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _repos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final repo = _repos[index];
                            final selected = _selectedUrls.contains(repo.htmlUrl);
                            return CheckboxListTile(
                              value: selected,
                              activeColor: kPortfolioAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: selected ? kPortfolioAccent : AppColors.glassBorder,
                                ),
                              ),
                              tileColor: AppColors.card,
                              title: Text(
                                repo.name,
                                style: TextStyle(
                                  color: kPortfolioTextPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${repo.language ?? 'Code'} • ★ ${repo.stargazersCount}${repo.description.isNotEmpty ? '\n${repo.description}' : ''}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedUrls.add(repo.htmlUrl);
                                  } else {
                                    _selectedUrls.remove(repo.htmlUrl);
                                  }
                                });
                              },
                            );
                          },
                        ),
            ),
            if (_repos.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: (_importing || _selectedUrls.isEmpty) ? null : _importSelected,
                  icon: _importing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_done_rounded, size: 18),
                  label: Text(
                    _importing
                        ? 'Importing...'
                        : 'Import ${_selectedUrls.length} Selected Repo(s)',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
