import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/localization/app_locale_controller.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/billing/data/billing_client.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';

/// Bilingual EN/AR Checkout Sheet supporting:
/// - Global USD via Stripe Checkout ($7/mo or $19 one-time)
/// - Egypt / MENA EGP via Paymob Unified Checkout (Card, Meeza, Mobile Wallets, Fawry)
Future<void> showProCheckoutSheet({
  required BuildContext context,
  required String uid,
  required String email,
  required String fullName,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ProCheckoutSheetBody(
      uid: uid,
      email: email,
      fullName: fullName,
    ),
  );
}

class _ProCheckoutSheetBody extends StatefulWidget {
  final String uid;
  final String email;
  final String fullName;

  const _ProCheckoutSheetBody({
    required this.uid,
    required this.email,
    required this.fullName,
  });

  @override
  State<_ProCheckoutSheetBody> createState() => _ProCheckoutSheetBodyState();
}

class _ProCheckoutSheetBodyState extends State<_ProCheckoutSheetBody> {
  BillingRegion _region = BillingRegion.egyptEgp;
  BillingPlan _plan = BillingPlan.oneTime;
  final _phoneCtrl = TextEditingController(text: '+2010');
  bool _loading = false;
  String? _statusMessage;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _startCheckout() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    final result = await BillingClient.createCheckoutSession(
      region: _region,
      plan: _plan,
      uid: widget.uid,
      email: widget.email,
      fullName: widget.fullName,
      phone: _phoneCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _loading = false;
      _statusMessage = result.message;
    });

    if (result.ok && result.checkoutUrl != null) {
      await launchUrl(Uri.parse(result.checkoutUrl!), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = AppLocaleController.isArabic;
    final price = BillingClient.priceLabel(_region, _plan);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isAr ? 'الترقية إلى Job-Hunt Pro' : 'Upgrade to Job-Hunt Pro',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                isAr
                    ? 'اختر وسيلة الدفع: Paymob/Fawry داخل مصر بالجنيه، أو Stripe عالمياً بالدولار.'
                    : 'Pay in EGP via Paymob (Card, Meeza, Wallets, Fawry) or globally in USD via Stripe.',
                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(isAr ? 'مصر (جنيه · Paymob / Fawry)' : 'Egypt (EGP · Paymob / Fawry)'),
                    selected: _region == BillingRegion.egyptEgp,
                    onSelected: (_) => setState(() => _region = BillingRegion.egyptEgp),
                  ),
                  ChoiceChip(
                    label: Text(isAr ? 'عالمي (دولار · Stripe)' : 'Global (USD · Stripe)'),
                    selected: _region == BillingRegion.globalUsd,
                    onSelected: (_) => setState(() => _region = BillingRegion.globalUsd),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(isAr ? 'دفعة واحدة (الأوفر)' : 'One-Time Launch Pass'),
                    selected: _plan == BillingPlan.oneTime,
                    onSelected: (_) => setState(() => _plan = BillingPlan.oneTime),
                  ),
                  ChoiceChip(
                    label: Text(isAr ? 'اشتراك شهري' : 'Monthly Subscription'),
                    selected: _plan == BillingPlan.monthly,
                    onSelected: (_) => setState(() => _plan = BillingPlan.monthly),
                  ),
                ],
              ),
              if (_region == BillingRegion.egyptEgp) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: isAr ? 'رقم الهاتف (لمحافظ الموبايل / فوري)' : 'Egyptian Phone (for Wallets / Fawry)',
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Text(isAr ? 'الإجمالي' : 'Total',
                        style: TextStyle(color: kPortfolioTextSecondary, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(price,
                        style: TextStyle(color: kPortfolioAccent, fontSize: 18, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 10),
                Text(_statusMessage!, style: const TextStyle(color: Colors.amber, fontSize: 12)),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _loading ? null : _startCheckout,
                icon: const Icon(Icons.lock_outline, size: 17),
                label: Text(
                  _loading
                      ? (isAr ? 'جاري التحويل...' : 'Opening Checkout...')
                      : (_region == BillingRegion.egyptEgp
                          ? (isAr ? 'ادفع عبر Paymob / فوري ($price)' : 'Pay with Paymob / Fawry ($price)')
                          : (isAr ? 'ادفع عبر Stripe ($price)' : 'Pay with Stripe ($price)')),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
