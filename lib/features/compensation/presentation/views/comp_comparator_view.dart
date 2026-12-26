import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/compensation/data/models/comp_offer_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Levels.fyi-style Total Compensation & Offer Comparator + Anonymous Benchmarks.
class CompComparatorView extends StatefulWidget {
  final UserModel currentUser;

  const CompComparatorView({super.key, required this.currentUser});

  @override
  State<CompComparatorView> createState() => _CompComparatorViewState();
}

class _CompComparatorViewState extends State<CompComparatorView> {
  final List<CompOfferModel> _offers = [
    const CompOfferModel(
      label: 'Offer A (Big Tech)',
      baseSalary: 145000,
      annualBonus: 18000,
      signOnBonus: 20000,
      fourYearEquityGrant: 160000,
    ),
    const CompOfferModel(
      label: 'Offer B (Series B Startup)',
      baseSalary: 135000,
      annualBonus: 10000,
      signOnBonus: 10000,
      fourYearEquityGrant: 240000,
    ),
  ];

  double _equityMultiplier = 1.0;

  CollectionReference<Map<String, dynamic>> get _benchmarksRef =>
      FirebaseFirestore.instance.collection('salary_benchmarks');

  String _fmtMoney(double value) {
    final k = value / 1000.0;
    return '\$${k.toStringAsFixed(1)}k';
  }

  Future<void> _addOfferDialog() async {
    final labelCtrl = TextEditingController(text: 'Offer ${_offers.length + 1}');
    final baseCtrl = TextEditingController(text: '140000');
    final bonusCtrl = TextEditingController(text: '15000');
    final signOnCtrl = TextEditingController(text: '15000');
    final equityCtrl = TextEditingController(text: '120000');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Job Offer to Compare',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Offer Label')),
              const SizedBox(height: 8),
              TextField(
                controller: baseCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Annual Base Salary (USD)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bonusCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Annual Cash Bonus (USD)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: signOnCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Year-1 Sign-On Bonus (USD)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: equityCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total 4-Year Equity Grant (USD)'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  setState(() {
                    _offers.add(CompOfferModel(
                      label: labelCtrl.text.trim().isEmpty ? 'Offer' : labelCtrl.text.trim(),
                      baseSalary: double.tryParse(baseCtrl.text.trim()) ?? 0,
                      annualBonus: double.tryParse(bonusCtrl.text.trim()) ?? 0,
                      signOnBonus: double.tryParse(signOnCtrl.text.trim()) ?? 0,
                      fourYearEquityGrant: double.tryParse(equityCtrl.text.trim()) ?? 0,
                    ));
                  });
                  Navigator.of(ctx).pop();
                },
                child: const Text('Add Offer', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitBenchmarkDialog() async {
    final roleCtrl = TextEditingController(text: 'Senior Flutter Engineer');
    final levelCtrl = TextEditingController(text: 'L5 / Senior');
    final companyCtrl = TextEditingController(text: 'Tech Co');
    final locationCtrl = TextEditingController(text: 'Remote / MENA');
    final baseCtrl = TextEditingController(text: '120000');
    final equityCtrl = TextEditingController(text: '30000');
    final bonusCtrl = TextEditingController(text: '12000');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Submit Anonymous Salary Data',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role')),
              const SizedBox(height: 8),
              TextField(controller: levelCtrl, decoration: const InputDecoration(labelText: 'Level')),
              const SizedBox(height: 8),
              TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company')),
              const SizedBox(height: 8),
              TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
              const SizedBox(height: 8),
              TextField(
                controller: baseCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Base Salary (USD/yr)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: equityCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Annual Equity (USD/yr)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bonusCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Annual Bonus (USD/yr)'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  final entry = SalaryBenchmarkEntry(
                    id: '',
                    role: roleCtrl.text.trim(),
                    level: levelCtrl.text.trim(),
                    location: locationCtrl.text.trim(),
                    company: companyCtrl.text.trim(),
                    baseSalary: double.tryParse(baseCtrl.text.trim()) ?? 0,
                    annualEquity: double.tryParse(equityCtrl.text.trim()) ?? 0,
                    annualBonus: double.tryParse(bonusCtrl.text.trim()) ?? 0,
                  );
                  await _benchmarksRef.add(entry.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Anonymous benchmark submitted!')),
                    );
                  }
                },
                child: const Text('Submit Benchmark', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adjusted = _offers
        .map((o) => CompOfferModel(
              label: o.label,
              baseSalary: o.baseSalary,
              annualBonus: o.annualBonus,
              signOnBonus: o.signOnBonus,
              fourYearEquityGrant: o.fourYearEquityGrant,
              equityGrowthMultiplier: _equityMultiplier,
            ))
        .toList();

    adjusted.sort((a, b) => b.fourYearAvgTotalComp.compareTo(a.fourYearAvgTotalComp));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Total Comp & Offers', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Add Offer',
            onPressed: _addOfferDialog,
            icon: Icon(Icons.add_rounded, color: kPortfolioAccent),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Equity Growth Scenario',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text('${_equityMultiplier.toStringAsFixed(1)}x',
                        style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800)),
                  ],
                ),
                Slider(
                  value: _equityMultiplier,
                  min: 0.5,
                  max: 3.0,
                  divisions: 10,
                  activeColor: kPortfolioAccent,
                  onChanged: (v) => setState(() => _equityMultiplier = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...adjusted.asMap().entries.map((entry) {
            final idx = entry.key;
            final o = entry.value;
            final isTop = idx == 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isTop ? const Color(0xFF10B981) : AppColors.glassBorder,
                  width: isTop ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(o.label,
                            style: TextStyle(
                                color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                      ),
                      if (isTop)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Highest 4-Yr Avg',
                              style: TextStyle(
                                  color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 11)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _stat('Year-1 TC', _fmtMoney(o.yearOneTotalComp)),
                      _stat('4-Yr Avg TC', _fmtMoney(o.fourYearAvgTotalComp)),
                      _stat('Base', _fmtMoney(o.baseSalary)),
                      _stat('Equity/yr', _fmtMoney(o.annualEquity)),
                      _stat('4-Yr Total', _fmtMoney(o.fourYearCumulative)),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),
          Row(
            children: [
              Text('Community Salary Benchmarks',
                  style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
              const Spacer(),
              TextButton.icon(
                onPressed: _submitBenchmarkDialog,
                icon: Icon(Icons.add_chart_rounded, size: 17, color: kPortfolioAccent),
                label: Text('Submit Yours', style: TextStyle(color: kPortfolioAccent)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _benchmarksRef.orderBy('createdAt', descending: true).limit(20).snapshots(),
            builder: (context, snap) {
              final items = (snap.data?.docs ?? [])
                  .map((d) => SalaryBenchmarkEntry.fromMap(d.data(), d.id))
                  .toList();
              if (items.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Text(
                    'No community benchmarks yet. Share an anonymous data point to kick off transparent pay bands!',
                    style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                  ),
                );
              }
              return Column(
                children: items
                    .map((b) => Container(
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
                                    Text('${b.role} • ${b.level}',
                                        style: TextStyle(
                                            color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                                    Text('${b.company} · ${b.location}',
                                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              Text(
                                '${_fmtMoney(b.totalComp)}/yr',
                                style: TextStyle(
                                    color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
        Text(label, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 11)),
      ],
    );
  }
}
