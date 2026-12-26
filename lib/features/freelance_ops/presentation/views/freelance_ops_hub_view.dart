import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/freelance_ops/data/models/freelance_ops_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 4: Freelance Operations, Contracts, Milestones, Timesheets, Agencies & FMS.
class FreelanceOpsHubView extends StatefulWidget {
  final UserModel user;

  const FreelanceOpsHubView({super.key, required this.user});

  @override
  State<FreelanceOpsHubView> createState() => _FreelanceOpsHubViewState();
}

class _FreelanceOpsHubViewState extends State<FreelanceOpsHubView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  String _taxForm = 'W-8BEN';

  CollectionReference<Map<String, dynamic>> get _milestonesRef => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('milestones_payments');

  CollectionReference<Map<String, dynamic>> get _timesheetsRef => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('timesheets');

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _addMilestoneSheet() async {
    final contractCtrl = TextEditingController(text: 'Mobile App MVP');
    final nameCtrl = TextEditingController(text: 'Milestone 1: Architecture & Auth');
    final amountCtrl = TextEditingController(text: '1800');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create Payment Milestone (${ProviderAdapterRegistry.payments.badgeLabel})',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: contractCtrl, decoration: const InputDecoration(labelText: 'Contract / Project')),
              const SizedBox(height: 8),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Milestone Deliverable')),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (USD)'),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  final m = MilestonePaymentModel(
                    id: '',
                    contractTitle: contractCtrl.text.trim(),
                    milestoneName: nameCtrl.text.trim(),
                    amountUsd: double.tryParse(amountCtrl.text.trim()) ?? 0,
                  );
                  await _milestonesRef.add(m.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Milestone', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addTimesheetSheet() async {
    final projectCtrl = TextEditingController(text: 'Client Consulting');
    final hoursCtrl = TextEditingController(text: '4.5');
    final rateCtrl = TextEditingController(text: '95');
    final noteCtrl = TextEditingController(text: 'API integration & test suite');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Log Billable Time Entry',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: projectCtrl, decoration: const InputDecoration(labelText: 'Project')),
              const SizedBox(height: 8),
              TextField(
                controller: hoursCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Hours'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: rateCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Hourly Rate (USD)'),
              ),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Work Summary')),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  final entry = TimesheetEntryModel(
                    id: '',
                    projectTitle: projectCtrl.text.trim(),
                    hours: double.tryParse(hoursCtrl.text.trim()) ?? 0,
                    hourlyRateUsd: double.tryParse(rateCtrl.text.trim()) ?? 0,
                    note: noteCtrl.text.trim(),
                  );
                  await _timesheetsRef.add(entry.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Time Entry', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final payAdapter = ProviderAdapterRegistry.payments;
    final esignAdapter = ProviderAdapterRegistry.eSign;
    final taxAdapter = ProviderAdapterRegistry.taxCompliance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Freelance Ops & FMS', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Milestones'),
            Tab(text: 'SOW & E-Sign'),
            Tab(text: 'Timesheets'),
            Tab(text: 'Agency, Tax & FMS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Milestone Payments
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _adapterBanner(
                '${payAdapter.name} (${payAdapter.badgeLabel}): Client-funded milestone workflow. Not labeled regulated legal escrow unless supported by Stripe Connect & jurisdiction.',
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _addMilestoneSheet,
                icon: const Icon(Icons.add_card_rounded),
                label: const Text('New Milestone', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _milestonesRef.snapshots(),
                builder: (context, snap) {
                  final list = (snap.data?.docs ?? [])
                      .map((d) => MilestonePaymentModel.fromMap(d.data(), d.id))
                      .toList();
                  if (list.isEmpty) {
                    return Text('No payment milestones yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: list.map((m) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${m.contractTitle} · ${m.milestoneName}',
                                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                                    Text('\$${m.amountUsd.toStringAsFixed(0)} · Status: ${m.status}',
                                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              if (m.status != 'released')
                                OutlinedButton(
                                  onPressed: () => _milestonesRef.doc(m.id).update({'status': m.nextStatus}),
                                  child: Text('→ ${m.nextStatus}'),
                                ),
                            ],
                          ),
                        )).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 2: E-Sign SOW & NDAs
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _adapterBanner('${esignAdapter.name} (${esignAdapter.badgeLabel}): ${esignAdapter.setupInstructions}'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Auditable SOW & Mutual NDA Templates',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      'Generate versioned Statements of Work and Mutual NDAs directly from accepted scope estimates and route envelopes through your configured E-Sign provider.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(widget.user.uid)
                            .collection('contracts_esign')
                            .add({
                          'type': 'Mutual NDA + SOW v1',
                          'provider': esignAdapter.id,
                          'mode': esignAdapter.badgeLabel,
                          'status': 'draft_test_envelope',
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Auditable SOW + NDA test envelope created!')),
                          );
                        }
                      },
                      icon: const Icon(Icons.draw_rounded),
                      label: const Text('Create SOW + NDA Envelope', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 3: Time Tracking & Client Approvals
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _addTimesheetSheet,
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Log Billable Hours', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _timesheetsRef.orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snap) {
                  final items = (snap.data?.docs ?? [])
                      .map((d) => TimesheetEntryModel.fromMap(d.data(), d.id))
                      .toList();
                  if (items.isEmpty) {
                    return Text('No billable hours logged yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: items.map((t) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${t.projectTitle} · ${t.hours}h (\$${t.billableTotal.toStringAsFixed(0)})',
                                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                                    Text(t.note, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _timesheetsRef.doc(t.id).update({'clientApproved': !t.clientApproved}),
                                child: Text(t.clientApproved ? 'Approved ✓' : 'Approve'),
                              ),
                            ],
                          ),
                        )).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 4: Agency Profiles, Hosted Tax Compliance & Company FMS
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _adapterBanner('${taxAdapter.name} (${taxAdapter.badgeLabel}): ${taxAdapter.setupInstructions}'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Global Tax Form Selection (No Raw TIN/SSN Stored)',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _taxForm,
                      items: const ['W-8BEN', 'W-9', 'VAT / EU Reverse Charge']
                          .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                          .toList(),
                      onChanged: (v) => setState(() => _taxForm = v ?? _taxForm),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Agency Studio Roster & Company FMS Governance: Pool multi-member studio portfolios, enforce monthly spend caps, and consolidate contractor invoices in one dashboard.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _adapterBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 12)),
    );
  }
}
