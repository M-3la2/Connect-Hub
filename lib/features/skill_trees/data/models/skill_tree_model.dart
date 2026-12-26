/// Interactive visual skill tree node (inspired by roadmap.sh).
class SkillTreeNode {
  final String id;
  final String title;
  final String phase;

  const SkillTreeNode({
    required this.id,
    required this.title,
    required this.phase,
  });
}

class SkillTreeTemplate {
  final String id;
  final String title;
  final List<SkillTreeNode> nodes;

  const SkillTreeTemplate({
    required this.id,
    required this.title,
    required this.nodes,
  });

  double masteryPercent(Set<String> completedIds) {
    if (nodes.isEmpty) return 0;
    final done = nodes.where((n) => completedIds.contains(n.id)).length;
    return (done / nodes.length) * 100;
  }

  static const List<SkillTreeTemplate> templates = [
    SkillTreeTemplate(
      id: 'flutter_architect',
      title: 'Flutter Architect',
      nodes: [
        SkillTreeNode(id: 'dart_async', title: 'Dart 3, Streams & Isolates', phase: 'Foundation'),
        SkillTreeNode(id: 'bloc_clean', title: 'BLoC / Clean Architecture', phase: 'Architecture'),
        SkillTreeNode(id: 'firebase_rules', title: 'Firestore Modeling & Security Rules', phase: 'Backend'),
        SkillTreeNode(id: 'web_perf', title: 'Responsive Web & Performance Profiling', phase: 'Scale'),
        SkillTreeNode(id: 'ci_testing', title: 'Widget/Integration Testing & CI/CD', phase: 'Quality'),
      ],
    ),
    SkillTreeTemplate(
      id: 'ai_engineer',
      title: 'AI Systems Engineer',
      nodes: [
        SkillTreeNode(id: 'fastapi_async', title: 'FastAPI Async & Pydantic v2', phase: 'Foundation'),
        SkillTreeNode(id: 'structured_llm', title: 'Structured JSON Prompting & Grounding', phase: 'Core AI'),
        SkillTreeNode(id: 'rag_eval', title: 'Embeddings, Semantic Search & Evals', phase: 'Retrieval'),
        SkillTreeNode(id: 'hallucination_guard', title: 'Zero-Hallucination Validation Pipelines', phase: 'Reliability'),
        SkillTreeNode(id: 'docker_cloud', title: 'Docker & Cloud Run Production Deploy', phase: 'Scale'),
      ],
    ),
    SkillTreeTemplate(
      id: 'backend_scale',
      title: 'Backend & Cloud Scale',
      nodes: [
        SkillTreeNode(id: 'api_design', title: 'REST Contracts & Idempotency', phase: 'Foundation'),
        SkillTreeNode(id: 'db_indexing', title: 'NoSQL / SQL Indexing & Caching', phase: 'Data'),
        SkillTreeNode(id: 'auth_rbac', title: 'JWT, OAuth & Fine-Grained RBAC', phase: 'Security'),
        SkillTreeNode(id: 'observability', title: 'Structured Logging & Latency SLOs', phase: 'Ops'),
        SkillTreeNode(id: 'queues', title: 'Async Workers & Retry Backoff', phase: 'Resilience'),
      ],
    ),
  ];
}
