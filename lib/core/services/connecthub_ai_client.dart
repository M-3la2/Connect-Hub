import 'package:dio/dio.dart';
import 'package:connecthub/core/config/app_config.dart';

/// Response model for "Ask My Portfolio" zero-hallucination Q&A.
class AskPortfolioAnswer {
  final String answer;
  final List<String> groundedFacts;
  final String confidence;
  final String source;

  const AskPortfolioAnswer({
    required this.answer,
    this.groundedFacts = const [],
    this.confidence = 'high',
    this.source = 'gemini',
  });

  factory AskPortfolioAnswer.fromMap(Map<String, dynamic> map) {
    return AskPortfolioAnswer(
      answer: (map['answer'] as String?) ?? "That information isn't listed in this portfolio.",
      groundedFacts: (map['grounded_facts'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      confidence: (map['confidence'] as String?) ?? 'medium',
      source: (map['source'] as String?) ?? 'gemini',
    );
  }
}

/// Response model for Job Description ATS Matcher & Skill-Gap Coach.
class AtsAnalysisResult {
  final int matchScore;
  final List<String> matchedSkills;
  final List<String> missingSkills;
  final List<String> strengths;
  final List<String> improvements;
  final List<String> tailoredBullets;
  final String coverLetterDraft;
  final String source;

  const AtsAnalysisResult({
    required this.matchScore,
    this.matchedSkills = const [],
    this.missingSkills = const [],
    this.strengths = const [],
    this.improvements = const [],
    this.tailoredBullets = const [],
    this.coverLetterDraft = '',
    this.source = 'gemini',
  });

  factory AtsAnalysisResult.fromMap(Map<String, dynamic> map) {
    return AtsAnalysisResult(
      matchScore: (map['match_score'] as num?)?.toInt() ?? 0,
      matchedSkills: (map['matched_skills'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      missingSkills: (map['missing_skills'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      strengths: (map['strengths'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      improvements: (map['improvements'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      tailoredBullets: (map['tailored_bullets'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      coverLetterDraft: (map['cover_letter_draft'] as String?) ?? '',
      source: (map['source'] as String?) ?? 'gemini',
    );
  }
}

/// Single candidate match from AI Semantic Talent Search.
class SemanticTalentMatch {
  final String uid;
  final String name;
  final String? headline;
  final String? username;
  final int score;
  final List<String> matchedTerms;
  final String reason;

  const SemanticTalentMatch({
    required this.uid,
    required this.name,
    this.headline,
    this.username,
    required this.score,
    this.matchedTerms = const [],
    required this.reason,
  });

  factory SemanticTalentMatch.fromMap(Map<String, dynamic> map) {
    return SemanticTalentMatch(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? 'User',
      headline: map['headline'] as String?,
      username: map['username'] as String?,
      score: (map['score'] as num?)?.toInt() ?? 0,
      matchedTerms: (map['matched_terms'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      reason: (map['reason'] as String?) ?? '',
    );
  }
}

/// Single mock interview question returned by `/ai/interview/start`.
class MockInterviewQuestion {
  final String id;
  final String category;
  final String question;
  final String focusArea;

  const MockInterviewQuestion({
    required this.id,
    required this.category,
    required this.question,
    this.focusArea = '',
  });

  factory MockInterviewQuestion.fromMap(Map<String, dynamic> map) {
    return MockInterviewQuestion(
      id: (map['id'] as String?) ?? 'q',
      category: (map['category'] as String?) ?? 'technical',
      question: (map['question'] as String?) ?? '',
      focusArea: (map['focus_area'] as String?) ?? '',
    );
  }
}

/// Evaluation of a candidate's mock interview answer.
class MockInterviewEvaluation {
  final int score;
  final List<String> strengths;
  final List<String> improvements;
  final String sampleStrongAnswer;

  const MockInterviewEvaluation({
    required this.score,
    this.strengths = const [],
    this.improvements = const [],
    this.sampleStrongAnswer = '',
  });

  factory MockInterviewEvaluation.fromMap(Map<String, dynamic> map) {
    return MockInterviewEvaluation(
      score: (map['score'] as num?)?.toInt() ?? 70,
      strengths: (map['strengths'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      improvements: (map['improvements'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      sampleStrongAnswer: (map['sample_strong_answer'] as String?) ?? '',
    );
  }
}

/// Salary benchmark and counter-offer negotiation script.
class SalaryNegotiationPlan {
  final String assessment;
  final int suggestedCounterBaseUsd;
  final List<String> talkingPoints;
  final String negotiationEmailScript;

  const SalaryNegotiationPlan({
    required this.assessment,
    required this.suggestedCounterBaseUsd,
    this.talkingPoints = const [],
    required this.negotiationEmailScript,
  });

  factory SalaryNegotiationPlan.fromMap(Map<String, dynamic> map) {
    return SalaryNegotiationPlan(
      assessment: (map['assessment'] as String?) ?? '',
      suggestedCounterBaseUsd: (map['suggested_counter_base_usd'] as num?)?.toInt() ?? 0,
      talkingPoints: (map['talking_points'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      negotiationEmailScript: (map['negotiation_email_script'] as String?) ?? '',
    );
  }
}

/// Milestone item in a 12-week career roadmap.
class CareerMilestoneItem {
  final String weekRange;
  final String title;
  final String deliverable;

  const CareerMilestoneItem({
    required this.weekRange,
    required this.title,
    required this.deliverable,
  });

  factory CareerMilestoneItem.fromMap(Map<String, dynamic> map) {
    return CareerMilestoneItem(
      weekRange: (map['week_range'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      deliverable: (map['deliverable'] as String?) ?? '',
    );
  }
}

/// Single message step in a 3-step cold outreach sequence.
class OutreachMessageStep {
  final String stepLabel;
  final String subject;
  final String message;

  const OutreachMessageStep({
    required this.stepLabel,
    required this.subject,
    required this.message,
  });

  factory OutreachMessageStep.fromMap(Map<String, dynamic> map) {
    return OutreachMessageStep(
      stepLabel: (map['step_label'] as String?) ?? 'Step',
      subject: (map['subject'] as String?) ?? '',
      message: (map['message'] as String?) ?? '',
    );
  }
}

/// HTTP client for Phase 2 endpoints on `connecthub-ai`, with local grounded
/// fallbacks so features stay responsive even when the local backend is offline.
class ConnectHubAiClient {
  final Dio _dio;
  final String baseUrl;

  ConnectHubAiClient({
    Dio? dio,
    String? baseUrl,
  })  : baseUrl = baseUrl ?? AppConfig.aiApiBaseUrl,
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 20),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  Future<AskPortfolioAnswer> askPortfolio({
    required String question,
    required Map<String, dynamic> portfolioSnapshot,
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/portfolio/ask',
        data: {
          'question': question,
          'portfolio_snapshot': portfolioSnapshot,
          'history': history,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data != null) {
        return AskPortfolioAnswer.fromMap(data);
      }
    } catch (_) {
      // Fall through to strictly grounded local fallback.
    }
    return localAskFallback(question, portfolioSnapshot);
  }

  Future<AtsAnalysisResult> analyzeAts({
    required String jobDescription,
    required Map<String, dynamic> portfolioSnapshot,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/ats/analyze',
        data: {
          'job_description': jobDescription,
          'portfolio_snapshot': portfolioSnapshot,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data != null) {
        return AtsAnalysisResult.fromMap(data);
      }
    } catch (_) {
      // Fall through to local deterministic ATS analyzer.
    }
    return localAtsFallback(jobDescription, portfolioSnapshot);
  }

  Future<List<SemanticTalentMatch>> semanticSearch({
    required String query,
    required List<Map<String, dynamic>> candidates,
    int topK = 10,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/search/semantic',
        data: {
          'query': query,
          'candidates': candidates,
          'top_k': topK,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final rawResults = data?['results'] as List<dynamic>?;
      if (rawResults != null) {
        return rawResults
            .whereType<Map<String, dynamic>>()
            .map(SemanticTalentMatch.fromMap)
            .toList();
      }
    } catch (_) {
      // Fall through to local semantic scoring.
    }
    return localSemanticSearchFallback(query, candidates, topK: topK);
  }

  Future<List<MockInterviewQuestion>> startMockInterview({
    required String targetRole,
    required Map<String, dynamic> portfolioSnapshot,
    int numQuestions = 5,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/interview/start',
        data: {
          'target_role': targetRole,
          'portfolio_snapshot': portfolioSnapshot,
          'num_questions': numQuestions,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final raw = data?['questions'] as List<dynamic>?;
      if (raw != null && raw.isNotEmpty) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(MockInterviewQuestion.fromMap)
            .toList();
      }
    } catch (_) {
      // Fall through to local grounded questions.
    }
    return localMockInterviewQuestions(targetRole, portfolioSnapshot, numQuestions: numQuestions);
  }

  Future<MockInterviewEvaluation> evaluateInterviewAnswer({
    required String targetRole,
    required String question,
    required String candidateAnswer,
    Map<String, dynamic> portfolioSnapshot = const {},
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/interview/evaluate',
        data: {
          'target_role': targetRole,
          'question': question,
          'candidate_answer': candidateAnswer,
          'portfolio_snapshot': portfolioSnapshot,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data != null) {
        return MockInterviewEvaluation.fromMap(data);
      }
    } catch (_) {
      // Fall through to local grounded evaluator.
    }
    return localEvaluateInterviewAnswer(targetRole, candidateAnswer);
  }

  Future<SalaryNegotiationPlan> negotiateSalary({
    required String role,
    required String location,
    required int offeredBaseUsd,
    String? offeredEquity,
    int yearsExperience = 2,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/salary/negotiate',
        data: {
          'role': role,
          'location': location,
          'offered_base_usd': offeredBaseUsd,
          if (offeredEquity != null) 'offered_equity': offeredEquity,
          'years_experience': yearsExperience,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data != null) return SalaryNegotiationPlan.fromMap(data);
    } catch (_) {
      // Fallback below
    }
    return localSalaryNegotiation(
      role: role,
      location: location,
      offeredBaseUsd: offeredBaseUsd,
      yearsExperience: yearsExperience,
    );
  }

  Future<List<CareerMilestoneItem>> generateCareerRoadmap({
    required String dreamRole,
    required Map<String, dynamic> portfolioSnapshot,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/roadmap/generate',
        data: {
          'dream_role': dreamRole,
          'portfolio_snapshot': portfolioSnapshot,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final raw = data?['milestones'] as List<dynamic>?;
      if (raw != null && raw.isNotEmpty) {
        return raw.whereType<Map<String, dynamic>>().map(CareerMilestoneItem.fromMap).toList();
      }
    } catch (_) {
      // Fallback below
    }
    return localCareerRoadmap(dreamRole);
  }

  Future<List<OutreachMessageStep>> generateOutreachSequence({
    required String recipientName,
    required String company,
    required String targetRole,
    required Map<String, dynamic> portfolioSnapshot,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/ai/outreach/sequence',
        data: {
          'recipient_name': recipientName,
          'company': company,
          'target_role': targetRole,
          'portfolio_snapshot': portfolioSnapshot,
        },
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final raw = data?['steps'] as List<dynamic>?;
      if (raw != null && raw.isNotEmpty) {
        return raw.whereType<Map<String, dynamic>>().map(OutreachMessageStep.fromMap).toList();
      }
    } catch (_) {
      // Fallback below
    }
    return localOutreachSequence(
      recipientName: recipientName,
      company: company,
      targetRole: targetRole,
      senderName: (portfolioSnapshot['name'] as String?) ?? 'Candidate',
    );
  }

  static List<OutreachMessageStep> localOutreachSequence({
    required String recipientName,
    required String company,
    required String targetRole,
    required String senderName,
  }) {
    return [
      OutreachMessageStep(
        stepLabel: 'Day 1 - Initial Outreach',
        subject: '$targetRole @ $company — Quick Intro',
        message:
            'Hi $recipientName, I admire what $company is building and would love to share my verified ConnectHub portfolio for the $targetRole role. Open to a quick 10-min chat?\n— $senderName',
      ),
      OutreachMessageStep(
        stepLabel: 'Day 4 - Polite Follow-Up',
        subject: 'Re: $targetRole @ $company',
        message:
            'Hi $recipientName, floating this back to the top of your inbox! Happy to send a 60s project demo if $company is still hiring for $targetRole.\n— $senderName',
      ),
      OutreachMessageStep(
        stepLabel: 'Day 9 - Value-Add Bump',
        subject: 'Staying connected — $company',
        message:
            'Hi $recipientName, no worries if timing is tight — would love to stay connected for future $targetRole openings at $company!\n— $senderName',
      ),
    ];
  }

  static SalaryNegotiationPlan localSalaryNegotiation({
    required String role,
    required String location,
    required int offeredBaseUsd,
    int yearsExperience = 2,
  }) {
    final counter = ((offeredBaseUsd * 1.12) / 1000).round() * 1000;
    return SalaryNegotiationPlan(
      assessment:
          'For a $role ($yearsExperience+ yrs) in $location, first offers typically have 10-15% room on base or sign-on bonus.',
      suggestedCounterBaseUsd: counter,
      talkingPoints: [
        'Anchor at \$$counter based on verified production project impact.',
        'If base is capped, negotiate sign-on bonus or additional equity.',
      ],
      negotiationEmailScript:
          'Hi Team,\n\nThank you for the $role offer! I am excited about the team and mission. Based on my experience and market benchmarks for $location, would you be open to moving the base to \$$counter?\n\nBest regards,',
    );
  }

  static List<CareerMilestoneItem> localCareerRoadmap(String dreamRole) {
    return [
      CareerMilestoneItem(
        weekRange: 'Weeks 1-3',
        title: 'Core Architecture & Skill-Gap Sprint',
        deliverable: 'Audit top 10 $dreamRole roles and close the top 2 missing skills.',
      ),
      const CareerMilestoneItem(
        weekRange: 'Weeks 4-6',
        title: 'Ship a Flagship Proof-of-Work Project',
        deliverable: 'Deploy one production-tested project with measurable impact metrics.',
      ),
      const CareerMilestoneItem(
        weekRange: 'Weeks 7-9',
        title: 'Public Writing & Community Proof',
        deliverable: 'Publish 2 engineering articles and launch on ConnectHub Launchpad.',
      ),
      const CareerMilestoneItem(
        weekRange: 'Weeks 10-12',
        title: 'Interview Loops & Offer Negotiation',
        deliverable: 'Run 5 AI mock interviews and negotiate your final offer.',
      ),
    ];
  }

  static List<MockInterviewQuestion> localMockInterviewQuestions(
    String targetRole,
    Map<String, dynamic> snapshot, {
    int numQuestions = 5,
  }) {
    final projects = (snapshot['projects'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final skills = (snapshot['skills'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final topProject = projects.isNotEmpty ? (projects.first['title']?.toString() ?? 'your top project') : 'your top project';
    final topSkill = skills.isNotEmpty ? skills.first : targetRole;

    return [
      MockInterviewQuestion(
        id: 'q1',
        category: 'architecture',
        question: 'Walk me through the architecture of $topProject and the biggest technical trade-off you made.',
        focusArea: 'System Design',
      ),
      MockInterviewQuestion(
        id: 'q2',
        category: 'technical',
        question: 'In $topSkill, how do you structure state management, error handling, and automated testing?',
        focusArea: topSkill,
      ),
      MockInterviewQuestion(
        id: 'q3',
        category: 'behavioral',
        question: 'Tell me about a tough bug or deadline crunch on $topProject and how you resolved it.',
        focusArea: 'STAR Ownership',
      ),
      MockInterviewQuestion(
        id: 'q4',
        category: 'architecture',
        question: 'If $topProject had to scale to 10x traffic tomorrow, what would break first?',
        focusArea: 'Scalability',
      ),
      MockInterviewQuestion(
        id: 'q5',
        category: 'behavioral',
        question: 'What impact would you aim to deliver in your first 90 days as a $targetRole?',
        focusArea: 'Role Fit',
      ),
    ].take(numQuestions).toList();
  }

  static MockInterviewEvaluation localEvaluateInterviewAnswer(
    String targetRole,
    String answer,
  ) {
    final words = answer.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final hasMetrics = RegExp(r'\d+%|\d+x|\d+\s*(ms|s|users|req)').hasMatch(answer.toLowerCase());
    final score = (45 + (words ~/ 3).clamp(0, 30) + (hasMetrics ? 15 : 0)).clamp(40, 92);

    return MockInterviewEvaluation(
      score: score,
      strengths: [
        'Directly addresses the interview question.',
        if (hasMetrics)
          'Includes concrete quantitative metrics.'
        else
          'Communicates your reasoning clearly.',
      ],
      improvements: [
        if (!hasMetrics) 'Add concrete numbers (latency, users, or percentage improvement).',
        'Frame your response using Situation -> Action -> Measurable Result.',
      ],
      sampleStrongAnswer:
          'For a $targetRole role, start by naming the core constraint, explain the two architectural options you weighed, state why you picked the simpler testable path, and close with the measurable outcome.',
    );
  }

  // ── Grounded Local Fallbacks ──────────────────────────────────────────────

  static AskPortfolioAnswer localAskFallback(
    String question,
    Map<String, dynamic> snapshot,
  ) {
    final q = question.toLowerCase();
    final name = (snapshot['name'] as String?) ?? 'This candidate';
    final skills = (snapshot['skills'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((s) => s.trim().isNotEmpty)
        .toList();
    final projects = (snapshot['projects'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final experiences = (snapshot['experience'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

    if (q.contains('skill') || q.contains('stack') || q.contains('tech')) {
      if (skills.isNotEmpty) {
        return AskPortfolioAnswer(
          answer: "$name's verified portfolio lists ${skills.length} skills: ${skills.take(8).join(', ')}.",
          groundedFacts: ['Skills: ${skills.take(8).join(', ')}'],
          confidence: 'high',
          source: 'local_grounded',
        );
      }
      return const AskPortfolioAnswer(
        answer: 'No skills are listed in this portfolio.',
        confidence: 'low',
        source: 'local_grounded',
      );
    }

    if (q.contains('project') || q.contains('built') || q.contains('app')) {
      if (projects.isNotEmpty) {
        final titles = projects.take(4).map((p) => p['title']?.toString() ?? 'Project').toList();
        return AskPortfolioAnswer(
          answer: '$name has showcased ${projects.length} project(s): ${titles.join(', ')}.',
          groundedFacts: titles.map((t) => 'Project: $t').toList(),
          confidence: 'high',
          source: 'local_grounded',
        );
      }
      return const AskPortfolioAnswer(
        answer: 'No projects are listed in this portfolio.',
        confidence: 'low',
        source: 'local_grounded',
      );
    }

    if (q.contains('experience') || q.contains('work') || q.contains('role') || q.contains('company')) {
      if (experiences.isNotEmpty) {
        final roles = experiences
            .take(4)
            .map((e) => '${e['role'] ?? 'Role'} at ${e['company'] ?? 'Company'}')
            .toList();
        return AskPortfolioAnswer(
          answer: "$name's work experience includes: ${roles.join('; ')}.",
          groundedFacts: roles,
          confidence: 'high',
          source: 'local_grounded',
        );
      }
      return const AskPortfolioAnswer(
        answer: 'No work experience entries are listed in this portfolio.',
        confidence: 'low',
        source: 'local_grounded',
      );
    }

    final headline = (snapshot['headline'] as String?) ?? '';
    final about = (snapshot['about'] as String?) ?? (snapshot['bio'] as String?) ?? '';
    if (headline.isNotEmpty || about.isNotEmpty) {
      return AskPortfolioAnswer(
        answer: '$name${headline.isNotEmpty ? ' — $headline' : ''}. $about'.trim(),
        groundedFacts: [
          if (headline.isNotEmpty) headline,
          '${projects.length} projects',
          '${skills.length} skills',
        ],
        confidence: 'medium',
        source: 'local_grounded',
      );
    }

    return const AskPortfolioAnswer(
      answer: "That information isn't listed in this portfolio.",
      confidence: 'low',
      source: 'local_grounded',
    );
  }

  static AtsAnalysisResult localAtsFallback(
    String jobDescription,
    Map<String, dynamic> snapshot,
  ) {
    final jdLower = jobDescription.toLowerCase();
    final skills = (snapshot['skills'] as List<dynamic>? ?? [])
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final matched = skills.where((s) => jdLower.contains(s.toLowerCase())).toList();

    const commonTech = [
      'flutter', 'dart', 'firebase', 'python', 'fastapi', 'react', 'typescript',
      'node', 'docker', 'kubernetes', 'aws', 'gcp', 'sql', 'git', 'ci/cd', 'ai',
    ];
    final portfolioBlob = snapshot.toString().toLowerCase();
    final missing = commonTech
        .where((t) => jdLower.contains(t) && !portfolioBlob.contains(t))
        .map((t) => t.length <= 3 ? t.toUpperCase() : '${t[0].toUpperCase()}${t.substring(1)}')
        .take(6)
        .toList();

    final denominator = (matched.length + missing.length).clamp(1, 20);
    final score = ((matched.length / denominator) * 100).round().clamp(20, 96);

    final name = (snapshot['name'] as String?) ?? 'Candidate';
    final projects = (snapshot['projects'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final bullets = projects.take(3).map((p) {
      final title = p['title']?.toString() ?? 'Project';
      final desc = p['description']?.toString() ?? '';
      return 'Built $title: ${desc.length > 120 ? '${desc.substring(0, 120)}...' : desc}';
    }).toList();

    return AtsAnalysisResult(
      matchScore: score,
      matchedSkills: matched,
      missingSkills: missing,
      strengths: [
        '${matched.length} verified portfolio skill(s) align directly with the job description.',
        '${projects.length} proof-of-work project(s) available to demonstrate execution.',
      ],
      improvements: [
        if (missing.isNotEmpty)
          'Add projects or verified experience covering: ${missing.take(4).join(', ')}.'
        else
          'Quantify measurable impact (users, latency, conversion) in your top project descriptions.',
      ],
      tailoredBullets: bullets,
      coverLetterDraft:
          'Dear Hiring Team,\n\nI am excited to apply for this role. My verified ConnectHub portfolio highlights hands-on work in ${matched.isNotEmpty ? matched.take(5).join(', ') : 'software engineering'} across ${projects.length} project(s).\n\nBest regards,\n$name',
      source: 'local_grounded',
    );
  }

  static List<SemanticTalentMatch> localSemanticSearchFallback(
    String query,
    List<Map<String, dynamic>> candidates, {
    int topK = 10,
  }) {
    final terms = RegExp(r'[a-zA-Z0-9+#]{2,}')
        .allMatches(query.toLowerCase())
        .map((m) => m.group(0)!)
        .toSet();
    if (terms.isEmpty) return const [];

    final results = <SemanticTalentMatch>[];
    for (final c in candidates) {
      final blob = c.toString().toLowerCase();
      final matched = terms.where(blob.contains).toList();
      if (matched.isEmpty) continue;
      final score = ((matched.length / terms.length) * 100).round().clamp(10, 100);
      results.add(
        SemanticTalentMatch(
          uid: (c['uid'] as String?) ?? '',
          name: (c['name'] as String?) ?? (c['displayName'] as String?) ?? 'User',
          headline: c['headline'] as String?,
          username: (c['username'] as String?) ?? (c['profileSlug'] as String?),
          score: score,
          matchedTerms: matched,
          reason: 'Matches ${matched.join(', ')}',
        ),
      );
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(topK).toList();
  }
}
