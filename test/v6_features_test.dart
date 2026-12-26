import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/events/data/models/tech_event_model.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/recruiter/data/models/shortlist_candidate_model.dart';
import 'package:connecthub/features/startups/data/models/startup_model.dart';

void main() {
  group('TechEventModel', () {
    test('tracks RSVP attendance and generates deterministic QR ticket code', () {
      final event = TechEventModel.fromMap({
        'hostUid': 'h1',
        'hostName': 'Mohamed Alaa',
        'title': 'AI Builders Demo Day',
        'description': 'Live 3-min product demos',
        'dateLabel': 'Sat, Dec 28 • 7:00 PM',
        'locationOrLink': 'Online',
        'attendeeIds': ['h1', 'u2'],
      }, id: 'ev12345');

      expect(event.isAttending('u2'), isTrue);
      expect(event.isAttending('u9'), isFalse);
      expect(event.ticketCodeFor('user99'), 'CH-TICKET-EV12-USER');
    });
  });

  group('StartupModel & ShortlistCandidateModel & 60s Pitch', () {
    test('StartupModel serializes industry, stage, and hiring status', () {
      final startup = StartupModel.fromMap({
        'founderUid': 'u1',
        'founderName': 'Mohamed Alaa',
        'name': 'ConnectHub Labs',
        'oneLiner': 'AI-first career & portfolio network',
        'industry': 'AI',
        'stage': 'Seed',
        'isHiring': true,
      }, id: 'st-1');

      expect(startup.industry, 'AI');
      expect(startup.stage, 'Seed');
      expect(startup.isHiring, isTrue);
    });

    test('ShortlistCandidateModel and UserModel pitchVideoUrl serialize cleanly', () {
      final cand = ShortlistCandidateModel.fromMap({
        'candidateUid': 'u2',
        'name': 'Sara Engineer',
        'headline': 'Staff Flutter Dev',
        'skills': ['Flutter', 'Firebase'],
        'projectsCount': 5,
        'experienceCount': 3,
      }, id: 'u2');

      expect(cand.projectsCount, 5);
      expect(cand.skills, contains('Flutter'));

      final user = UserModel.fromMap({
        'uid': 'u1',
        'name': 'Mohamed Alaa',
        'email': 'm@example.com',
        'pitchVideoUrl': 'https://loom.com/share/60s-pitch',
      });
      expect(user.pitchVideoUrl, 'https://loom.com/share/60s-pitch');
    });
  });
}
