import 'package:cloud_firestore/cloud_firestore.dart';

/// Single multiple-choice question in a timed Skill Assessment.
class AssessmentQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;

  const AssessmentQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}

/// Curated technical assessment track (inspired by Arc.dev & Credly).
class SkillAssessmentTrack {
  final String id;
  final String title;
  final int durationSeconds;
  final List<AssessmentQuestion> questions;

  const SkillAssessmentTrack({
    required this.id,
    required this.title,
    this.durationSeconds = 180,
    required this.questions,
  });

  static const List<SkillAssessmentTrack> tracks = [
    SkillAssessmentTrack(
      id: 'flutter',
      title: 'Flutter & Dart',
      durationSeconds: 180,
      questions: [
        AssessmentQuestion(
          prompt: 'Which widget tree optimization prevents unnecessary rebuilds of immutable subtrees?',
          options: ['const constructors', 'GlobalKey everywhere', 'setState in build()', 'StatefulBuilder'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'In BLoC/Cubit, what should happen inside a Cubit method when emitting new state?',
          options: ['Mutate existing state object in-place', 'Emit a new immutable state instance', 'Call Navigator.pop directly', 'Sleep the main isolate'],
          correctIndex: 1,
        ),
        AssessmentQuestion(
          prompt: 'What is the purpose of a RepaintBoundary widget?',
          options: ['Forces network caching', 'Isolates subtree painting into its own layer', 'Disables touch input', 'Compiles Dart to Wasm'],
          correctIndex: 1,
        ),
        AssessmentQuestion(
          prompt: 'Which Dart keyword defers heavy CPU work off the main UI thread?',
          options: ['Isolate.run', 'late final', 'sync*', 'covariant'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'Why use ListView.builder instead of Column inside SingleChildScrollView for 1,000 items?',
          options: ['It uses less RAM by lazily building visible items', 'Column cannot render Text widgets', 'ListView.builder disables scrolling', 'It skips layout constraints'],
          correctIndex: 0,
        ),
      ],
    ),
    SkillAssessmentTrack(
      id: 'python_fastapi',
      title: 'Python & FastAPI',
      durationSeconds: 180,
      questions: [
        AssessmentQuestion(
          prompt: 'Which library powers request/response validation and serialization in FastAPI?',
          options: ['Pydantic', 'NumPy', 'BeautifulSoup', 'Tkinter'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'What happens if you call a blocking time.sleep(5) inside an async def FastAPI endpoint?',
          options: ['It blocks the entire asyncio event loop', 'It spawns a new GPU thread', 'It returns HTTP 204 immediately', 'FastAPI automatically skips it'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'How does FastAPI cleanly swap services during automated testing?',
          options: ['app.dependency_overrides', 'sys.exit(0)', 'Deleting routers', 'Monkeypatching Python builtins'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'Which HTTP status code is most appropriate for a validation error on malformed JSON fields?',
          options: ['422 Unprocessable Entity', '200 OK', '301 Moved Permanently', '502 Bad Gateway'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'What ASGI server is standard for running FastAPI in production?',
          options: ['Uvicorn', 'Flask-Debug', 'SQLite', 'Pipenv'],
          correctIndex: 0,
        ),
      ],
    ),
    SkillAssessmentTrack(
      id: 'system_design',
      title: 'System Design',
      durationSeconds: 180,
      questions: [
        AssessmentQuestion(
          prompt: 'Why denormalize a user portfolio into a single public_portfolios snapshot document in Firestore?',
          options: ['Reduces read fan-out from 5+ queries to 1 fast read', 'Disables security rules', 'Increases cold-start latency', 'Prevents JSON serialization'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'What is the primary purpose of exponential backoff with jitter on external API retries?',
          options: ['Avoid thundering-herd retry storms during outages', 'Bypass authentication', 'Double payload size', 'Force synchronous execution'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'Which pattern prevents an analytics write failure from breaking a user-facing page load?',
          options: ['Fire-and-forget with swallowed errors', 'Blocking retry forever', 'Crashing the UI isolate', 'Disabling HTTPS'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'What is the main benefit of serving static web assets from a CDN?',
          options: ['Lower latency via edge caching closer to users', 'Eliminates database indexes', 'Replaces TLS certificates', 'Prevents browser rendering'],
          correctIndex: 0,
        ),
        AssessmentQuestion(
          prompt: 'When enforcing access control in a client-to-Firestore app, where must authorization rules live?',
          options: ['Server-side Firestore Security Rules', 'Client-side if-statements only', 'CSS styles', 'HTML meta tags'],
          correctIndex: 0,
        ),
      ],
    ),
  ];
}

/// Verifiable skill credential badge stored under `users/{uid}/skill_badges/{badgeId}`.
class VerifiedSkillBadge {
  final String id;
  final String trackId;
  final String trackTitle;
  final int scorePercent;
  final String verificationCode;
  final String tierLabel;
  final DateTime? earnedAt;

  const VerifiedSkillBadge({
    required this.id,
    required this.trackId,
    required this.trackTitle,
    required this.scorePercent,
    required this.verificationCode,
    required this.tierLabel,
    this.earnedAt,
  });

  static VerifiedSkillBadge evaluate({
    required SkillAssessmentTrack track,
    required Map<int, int> answers,
    required String uid,
  }) {
    int correct = 0;
    for (int i = 0; i < track.questions.length; i++) {
      if (answers[i] == track.questions[i].correctIndex) {
        correct++;
      }
    }
    final percent = ((correct / track.questions.length) * 100).round();
    final tier = percent >= 80
        ? 'Top 10% Vetted'
        : (percent >= 60 ? 'Verified Proficient' : 'Completed');
    final uidTag = uid.length >= 4 ? uid.substring(0, 4).toUpperCase() : 'USER';
    final code = 'CH-${track.id.toUpperCase()}-$uidTag-$percent';

    return VerifiedSkillBadge(
      id: track.id,
      trackId: track.id,
      trackTitle: track.title,
      scorePercent: percent,
      verificationCode: code,
      tierLabel: tier,
      earnedAt: DateTime.now(),
    );
  }

  factory VerifiedSkillBadge.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    final rawDate = map['earnedAt'];
    return VerifiedSkillBadge(
      id: doc.id,
      trackId: (map['trackId'] as String?) ?? doc.id,
      trackTitle: (map['trackTitle'] as String?) ?? 'Skill',
      scorePercent: (map['scorePercent'] as num?)?.toInt() ?? 0,
      verificationCode: (map['verificationCode'] as String?) ?? '',
      tierLabel: (map['tierLabel'] as String?) ?? 'Verified',
      earnedAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'trackId': trackId,
        'trackTitle': trackTitle,
        'scorePercent': scorePercent,
        'verificationCode': verificationCode,
        'tierLabel': tierLabel,
        'earnedAt': FieldValue.serverTimestamp(),
      };
}
