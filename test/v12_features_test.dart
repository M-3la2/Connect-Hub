import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/crm/data/models/crm_contact_model.dart';
import 'package:connecthub/features/speaking/data/models/speaker_talk_model.dart';
import 'package:connecthub/features/traction/data/models/mrr_project_model.dart';
import 'package:connecthub/features/uses_stack/data/models/uses_item_model.dart';

void main() {
  test('CrmContactModel calculates next follow-up date and overdue status', () {
    final last = DateTime(2026, 11, 1);
    final contact = CrmContactModel(
      id: 'c1',
      name: 'Lina',
      role: 'Staff Recruiter',
      company: 'Vercel',
      tag: 'Recruiter',
      cadenceDays: 30,
      lastContactedAt: last,
    );

    expect(contact.nextFollowUpDate, DateTime(2026, 12, 1));
    expect(contact.isDueAt(DateTime(2026, 11, 15)), isFalse);
    expect(contact.isDueAt(DateTime(2026, 12, 5)), isTrue);
  });

  test('UsesItemModel serializes category, tool name, and reason cleanly', () {
    const item = UsesItemModel(
      id: 'u1',
      category: 'AI & Agentic Stack',
      name: 'Cursor + MCP',
      why: 'Fast codebase navigation and agentic workflows',
      url: 'https://cursor.com',
    );

    final parsed = UsesItemModel.fromMap(item.toMap(), 'u1');
    expect(parsed.category, 'AI & Agentic Stack');
    expect(parsed.name, 'Cursor + MCP');
    expect(parsed.url, 'https://cursor.com');
  });

  test('SpeakerTalkModel advances CFP stages cleanly', () {
    const draft = SpeakerTalkModel(
      id: 't1',
      title: 'Scaling Flutter Web Portfolios',
      eventName: 'FlutterCon',
      eventDateLabel: 'Q2 2027',
      cfpStatus: 'Draft',
    );
    const delivered = SpeakerTalkModel(
      id: 't2',
      title: 'AI Agents in Production',
      eventName: 'PyCon',
      eventDateLabel: '2026',
      cfpStatus: 'Delivered',
    );

    expect(draft.nextCfpStatus, 'Submitted');
    expect(delivered.nextCfpStatus, 'Delivered');
  });

  test('MrrProjectModel calculates ARR and acquisition revenue multiple', () {
    const project = MrrProjectModel(
      id: 'p1',
      founderUid: 'f1',
      founderName: 'Mohamed',
      projectName: 'ConnectHub Pro',
      tagline: 'AI portfolio & career network',
      mrrUsd: 5000,
      momGrowthPercent: 22,
      activeUsers: 1200,
      openToAcquisition: true,
      askingPriceUsd: 240000,
    );

    expect(project.arrUsd, 60000);
    expect(project.revenueMultiple, 4.0);
  });
}
