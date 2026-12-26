import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/estimator/data/models/scope_estimate_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Interactive Project Scope & Budget Estimator that converts directly into
/// a structured client brief in Firestore.
class ScopeEstimatorView extends StatefulWidget {
  final UserModel user;

  const ScopeEstimatorView({super.key, required this.user});

  @override
  State<ScopeEstimatorView> createState() => _ScopeEstimatorViewState();
}

class _ScopeEstimatorViewState extends State<ScopeEstimatorView> {
  String _projectType = 'Mobile App (Flutter)';
  String _complexity = 'Standard';
  final Set<String> _addonIds = {'auth'};
  bool _rushDelivery = false;

  Future<void> _submitBrief(ScopeEstimateResult result) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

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
              Text('Lock In Project Brief',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                '$_projectType ($_complexity) • \$${result.minPriceUsd.toStringAsFixed(0)}–\$${result.maxPriceUsd.toStringAsFixed(0)} · ${result.minWeeks}–${result.maxWeeks} wks',
                style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Client Name / Company')),
              const SizedBox(height: 8),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Work Email')),
              const SizedBox(height: 8),
              TextField(controller: notesCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Project Goals')),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(widget.user.uid)
                      .collection('scope_briefs')
                      .add({
                    'projectType': _projectType,
                    'complexity': _complexity,
                    'addonIds': _addonIds.toList(),
                    'rushDelivery': _rushDelivery,
                    'minPriceUsd': result.minPriceUsd,
                    'maxPriceUsd': result.maxPriceUsd,
                    'minWeeks': result.minWeeks,
                    'maxWeeks': result.maxWeeks,
                    'clientName': nameCtrl.text.trim(),
                    'clientEmail': emailCtrl.text.trim(),
                    'notes': notesCtrl.text.trim(),
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Project scope brief saved!')),
                    );
                  }
                },
                child: const Text('Send Structured Brief', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedAddons = ScopeEstimatorEngine.defaultAddons
        .where((a) => _addonIds.contains(a.id))
        .toList();
    final estimate = ScopeEstimatorEngine.calculate(
      projectType: _projectType,
      complexity: _complexity,
      selectedAddons: selectedAddons,
      rushDelivery: _rushDelivery,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Project Scope Estimator', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ESTIMATED INVESTMENT',
                    style: TextStyle(color: kPortfolioTextSecondary, fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  '\$${estimate.minPriceUsd.toStringAsFixed(0)} – \$${estimate.maxPriceUsd.toStringAsFixed(0)}',
                  style: TextStyle(color: kPortfolioAccent, fontSize: 28, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated Timeline: ${estimate.minWeeks}–${estimate.maxWeeks} weeks',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('1. Project Type',
              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14.5)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ScopeEstimatorEngine.basePrices.keys.map((type) {
              return ChoiceChip(
                label: Text(type),
                selected: _projectType == type,
                onSelected: (_) => setState(() => _projectType = type),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('2. Complexity Level',
              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14.5)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ScopeEstimatorEngine.complexityMultipliers.keys.map((lvl) {
              return ChoiceChip(
                label: Text(lvl),
                selected: _complexity == lvl,
                onSelected: (_) => setState(() => _complexity = lvl),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('3. Feature Add-ons',
              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14.5)),
          const SizedBox(height: 6),
          ...ScopeEstimatorEngine.defaultAddons.map((addon) {
            final checked = _addonIds.contains(addon.id);
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: checked,
              title: Text(addon.label, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5)),
              subtitle: Text('+\$${addon.priceUsd.toStringAsFixed(0)} · +${addon.extraDays} days',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _addonIds.add(addon.id);
                  } else {
                    _addonIds.remove(addon.id);
                  }
                });
              },
            );
          }),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _rushDelivery,
            title: Text('Rush Delivery (+25% · 30% faster)',
                style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 13.5)),
            onChanged: (v) => setState(() => _rushDelivery = v),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPortfolioAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: () => _submitBrief(estimate),
            icon: const Icon(Icons.assignment_turned_in_rounded),
            label: const Text('Request This Scope', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
