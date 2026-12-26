import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/bounties/data/models/bounty_model.dart';
import 'package:connecthub/features/jobs/data/models/job_application_tracker_model.dart';
import 'package:connecthub/features/skill_trees/data/models/skill_tree_model.dart';

void main() {
  group('BountyModel', () {
    test('parses reward, tags, and claimant membership', () {
      final bounty = BountyModel.fromMap({
        'creatorUid': 'u1',
        'orgName': 'ConnectHub OSS',
        'title': 'Add WebAssembly PDF Worker',
        'description': 'Move PDF build to background worker',
        'rewardUsd': 500,
        'tags': ['Flutter', 'Wasm'],
        'claimantUids': ['u2'],
      }, id: 'b1');

      expect(bounty.rewardUsd, 500);
      expect(bounty.hasClaimed('u2'), isTrue);
      expect(bounty.hasClaimed('u3'), isFalse);
    });
  });

  group('TrackedApplicationModel & ApplicationStage', () {
    test('advances cleanly through Kanban stages', () {
      expect(ApplicationStage.saved.nextStage, ApplicationStage.applied);
      expect(ApplicationStage.applied.nextStage, ApplicationStage.interview);
      expect(ApplicationStage.interview.nextStage, ApplicationStage.offer);
      expect(ApplicationStage.offer.nextStage, isNull);

      final item = TrackedApplicationModel.fromMap({
        'company': 'Stripe',
        'role': 'Flutter Engineer',
        'stage': 'interview',
        'salaryTarget': '\$140k',
      }, id: 'a1');

      expect(item.stage, ApplicationStage.interview);
      expect(item.salaryTarget, '\$140k');
    });
  });

  group('SkillTreeTemplate', () {
    test('calculates mastery percentage accurately from completed node IDs', () {
      final tree = SkillTreeTemplate.templates.first;
      expect(tree.masteryPercent(const {}), 0);
      expect(
        tree.masteryPercent({tree.nodes[0].id, tree.nodes[1].id}),
        40.0,
      );
      expect(
        tree.masteryPercent(tree.nodes.map((n) => n.id).toSet()),
        100.0,
      );
    });
  });
}
