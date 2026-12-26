/// Daily 2-minute engineering challenge (inspired by LeetCode Daily).
class DailyChallengeItem {
  final String id;
  final String topic;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final int xpReward;

  const DailyChallengeItem({
    required this.id,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.xpReward = 50,
  });

  static const List<DailyChallengeItem> bank = [
    DailyChallengeItem(
      id: 'dc-1',
      topic: 'Distributed Systems',
      prompt: 'Why should write retries on payment APIs include an Idempotency-Key header?',
      options: [
        'Prevents charging the customer twice if a network timeout triggers a retry',
        'Compresses JSON response bodies by 50%',
        'Bypasses TLS certificate verification',
        'Increases database lock contention',
      ],
      correctIndex: 0,
      explanation: 'An Idempotency-Key lets the server safely return the original result on retries instead of executing a duplicate charge.',
    ),
    DailyChallengeItem(
      id: 'dc-2',
      topic: 'Flutter Performance',
      prompt: 'When animating a widget’s opacity or transform at 60/120fps, what avoids full widget rebuilds every frame?',
      options: [
        'Passing the static subtree as the child parameter of AnimatedBuilder',
        'Calling setState() on the root MaterialApp every 16ms',
        'Recreating GlobalKeys inside build()',
        'Running JSON decoding inside paint()',
      ],
      correctIndex: 0,
      explanation: 'Passing the unchanged subtree via `child` lets Flutter reuse the element and only repaint the animated wrapper.',
    ),
    DailyChallengeItem(
      id: 'dc-3',
      topic: 'Database Indexing',
      prompt: 'A Firestore query filters by `weekKey == X` and orders by `upvotesCount DESC`. What does Firestore need?',
      options: [
        'A composite index on (weekKey, upvotesCount)',
        'Disabling all security rules',
        'Moving every document into localStorage',
        'Replacing timestamps with random UUIDs',
      ],
      correctIndex: 0,
      explanation: 'Equality + range/orderBy on different fields requires a composite index in Firestore.',
    ),
    DailyChallengeItem(
      id: 'dc-4',
      topic: 'AI Engineering',
      prompt: 'What is the most reliable way to enforce zero-hallucination CV parsing with an LLM?',
      options: [
        'Cross-validate every extracted field against the source CV text and reject unverified claims',
        'Increase temperature to 2.0 for more creativity',
        'Remove the JSON schema constraint',
        'Skip PDF text extraction entirely',
      ],
      correctIndex: 0,
      explanation: 'Deterministic post-generation verification against the raw source text catches and strips fabricated entities.',
    ),
  ];

  /// Returns today's deterministic daily challenge based on UTC date.
  static DailyChallengeItem forDate([DateTime? date]) {
    final now = (date ?? DateTime.now()).toUtc();
    final dayOfYear = now.difference(DateTime.utc(now.year, 1, 1)).inDays;
    return bank[dayOfYear % bank.length];
  }

  static String dateKey([DateTime? date]) {
    final now = (date ?? DateTime.now()).toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
