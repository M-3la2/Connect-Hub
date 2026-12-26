import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:connecthub/core/services/portfolio_sync_service.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';

/// Represents a public GitHub repository fetched from GitHub REST API.
class GitHubRepoSummary {
  final String name;
  final String fullName;
  final String description;
  final String htmlUrl;
  final String? homepage;
  final String? language;
  final List<String> topics;
  final int stargazersCount;
  final bool isFork;
  final DateTime? updatedAt;

  const GitHubRepoSummary({
    required this.name,
    required this.fullName,
    required this.description,
    required this.htmlUrl,
    this.homepage,
    this.language,
    this.topics = const [],
    this.stargazersCount = 0,
    this.isFork = false,
    this.updatedAt,
  });

  factory GitHubRepoSummary.fromJson(Map<String, dynamic> json) {
    final rawHomepage = (json['homepage'] as String?)?.trim();
    return GitHubRepoSummary(
      name: (json['name'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      description: ((json['description'] as String?) ?? '').trim(),
      htmlUrl: (json['html_url'] as String?) ?? '',
      homepage: (rawHomepage != null && rawHomepage.isNotEmpty) ? rawHomepage : null,
      language: json['language'] as String?,
      topics: (json['topics'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .where((t) => t.trim().isNotEmpty)
          .toList(),
      stargazersCount: (json['stargazers_count'] as num?)?.toInt() ?? 0,
      isFork: (json['fork'] as bool?) ?? false,
      updatedAt: DateTime.tryParse((json['updated_at'] as String?) ?? ''),
    );
  }

  /// Converts this GitHub repository into a ConnectHub [ProjectModel].
  ProjectModel toProjectModel({String id = ''}) {
    final techs = <String>{
      if (language != null && language!.trim().isNotEmpty) language!.trim(),
      ...topics.take(5),
    }.toList();

    return ProjectModel(
      id: id,
      title: name,
      description: description.isNotEmpty
          ? description
          : 'Open-source repository ($fullName) with $stargazersCount stars.',
      technologies: techs,
      projectUrl: homepage,
      githubUrl: htmlUrl,
      isFeatured: stargazersCount >= 5,
      isVisible: true,
    );
  }
}

/// Fetches public repositories from GitHub and imports selected ones
/// into the user's Firestore portfolio (`users/{uid}/projects`).
class GitHubImportService {
  final Dio _dio;
  final FirebaseFirestore _firestore;
  final PortfolioSyncService _syncService;

  GitHubImportService({
    Dio? dio,
    FirebaseFirestore? firestore,
    PortfolioSyncService? syncService,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 12),
                headers: {'Accept': 'application/vnd.github+json'},
              ),
            ),
        _firestore = firestore ?? FirebaseFirestore.instance,
        _syncService = syncService ?? PortfolioSyncService();

  /// Normalizes a GitHub username or full profile URL into a clean username.
  static String normalizeUsername(String input) {
    final clean = input
        .trim()
        .replaceAll(RegExp(r'^https?:\/\/(www\.)?github\.com\/'), '')
        .replaceAll('@', '');
    return clean.split('/').first.trim();
  }

  /// Fetches public, non-fork repositories sorted by stars then recent updates.
  Future<List<GitHubRepoSummary>> fetchRepositories(
    String usernameOrUrl, {
    bool includeForks = false,
  }) async {
    final username = normalizeUsername(usernameOrUrl);
    if (username.isEmpty) {
      throw ArgumentError('Please enter a valid GitHub username.');
    }

    final response = await _dio.get<List<dynamic>>(
      'https://api.github.com/users/$username/repos',
      queryParameters: {
        'sort': 'updated',
        'per_page': 30,
      },
    );

    final rawList = response.data ?? const [];
    final repos = rawList
        .whereType<Map<String, dynamic>>()
        .map(GitHubRepoSummary.fromJson)
        .where((r) => includeForks || !r.isFork)
        .toList();

    repos.sort((a, b) => b.stargazersCount.compareTo(a.stargazersCount));
    return repos;
  }

  /// Imports selected repositories into `users/{uid}/projects` (skipping duplicates
  /// by `githubUrl`) and triggers a live portfolio sync.
  Future<int> importReposToPortfolio({
    required String uid,
    required List<GitHubRepoSummary> repos,
  }) async {
    if (repos.isEmpty) return 0;

    final col = _firestore.collection('users').doc(uid).collection('projects');
    final existingSnap = await col.get();
    final existingUrls = existingSnap.docs
        .map((d) => (d.data()['githubUrl'] as String?)?.toLowerCase().trim())
        .whereType<String>()
        .toSet();

    int importedCount = 0;
    for (final repo in repos) {
      if (existingUrls.contains(repo.htmlUrl.toLowerCase().trim())) {
        continue;
      }
      final project = repo.toProjectModel();
      await col.add(project.toMap());
      importedCount++;
    }

    if (importedCount > 0) {
      await _syncService.syncUserPortfolio(uid);
    }
    return importedCount;
  }
}
