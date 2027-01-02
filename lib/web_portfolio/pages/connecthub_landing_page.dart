import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/portfolio_config.dart';
import '../../core/localization/app_locale_controller.dart';

/// Pure helper for building shareable GitHub README & HTML portfolio badges.
class PortfolioEmbedBadgeBuilder {
  static String buildMarkdownBadge(String handle) {
    final clean = handle.trim().isEmpty ? 'your-handle' : handle.trim();
    final url = PortfolioConfig.buildUrl(clean);
    return '[![ConnectHub Portfolio](https://img.shields.io/badge/ConnectHub-Verified_Portfolio-D4AF37?style=for-the-badge)]($url)';
  }

  static String buildHtmlSnippet(String handle) {
    final clean = handle.trim().isEmpty ? 'your-handle' : handle.trim();
    final url = PortfolioConfig.buildUrl(clean);
    return '<a href="$url" target="_blank" rel="noopener">View $clean on ConnectHub</a>';
  }
}

/// Focused Single-Player Landing Page for ConnectHub:
/// CV-to-Portfolio Website Generator (EN/AR) + AI Job-Hunt Pro (ATS Matcher & Mock Interview).
class ConnectHubLandingPage extends StatefulWidget {
  const ConnectHubLandingPage({super.key});

  @override
  State<ConnectHubLandingPage> createState() => _ConnectHubLandingPageState();
}

class _ConnectHubLandingPageState extends State<ConnectHubLandingPage> {
  final _handleCtrl = TextEditingController();

  @override
  void dispose() {
    _handleCtrl.dispose();
    super.dispose();
  }

  void _openHandleOrApp() {
    final handle = _handleCtrl.text.trim();
    if (handle.isEmpty) {
      Navigator.of(context).pushNamed('/app');
      return;
    }
    Navigator.of(context).pushNamed('/portfolio/$handle');
  }

  void _showProPassDialog(bool isAr) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF14161E),
        title: Text(
          isAr ? 'باقة Pro للانطلاق' : 'ConnectHub Pro Launch Pass',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          isAr
              ? 'افتح جميع القوالب الأربعة، وإزالة العلامة المائية، ومطابقة الوظائف ATS غير المحدودة، ومدرب المقابلات بالذكاء الاصطناعي مقابل \$7 شهرياً أو \$19 دفعة واحدة. سجّل الدخول لبدء التجربة المجانية.'
              : 'Unlock all 4 luxury themes, watermark removal, unlimited ATS Job Matcher, AI Mock Interview Coach, and Ask-My-Portfolio AI for \$7/mo or \$19 one-time. Sign in to start free.',
          style: const TextStyle(color: Color(0xFFA1A7B8), fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isAr ? 'إغلاق' : 'Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              foregroundColor: const Color(0xFF0A0A0F),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushNamed('/app');
            },
            child: Text(
              isAr ? 'ابدأ مجاناً الآن' : 'Start Free Now',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocaleController.locale,
      builder: (context, locale, _) {
        final isAr = locale.languageCode == 'ar';
        final badgeMarkdown = PortfolioEmbedBadgeBuilder.buildMarkdownBadge(_handleCtrl.text);

        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: const Color(0xFF0B0C10),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Top Bar ─────────────────────────────────────────
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.hub, color: Color(0xFFD4AF37), size: 28),
                                SizedBox(width: 10),
                                Text(
                                  'ConnectHub',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Color(0xFF2E313D)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: AppLocaleController.toggleLanguage,
                                  icon: const Icon(Icons.translate, size: 16, color: Color(0xFFD4AF37)),
                                  label: Text(isAr ? 'EN' : 'العربية'),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD4AF37),
                                    foregroundColor: const Color(0xFF0A0A0F),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                  ),
                                  onPressed: () => Navigator.of(context).pushNamed('/app'),
                                  icon: const Icon(Icons.launch, size: 17),
                                  label: Text(
                                    isAr ? 'ابدأ مجاناً' : 'Upload CV — Free',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 44),

                        // ── Hero: Single-Player Value Prop ──────────────────
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: const Color(0xFF13151C),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF262936)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isAr
                                      ? 'مولد بورتفوليو بالذكاء الاصطناعي + مدرب التوظيف (EN / AR)'
                                      : 'CV-TO-PORTFOLIO GENERATOR + AI JOB-HUNT COACH (EN / AR)',
                                  style: const TextStyle(
                                    color: Color(0xFFD4AF37),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isAr
                                    ? 'حوّل سيرتك الذاتية إلى موقع بورتفوليو حي في 60 ثانية.'
                                    : 'Turn Your CV into a Live Portfolio Website in 60 Seconds.',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                  letterSpacing: -0.7,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isAr
                                    ? 'ارفع ملف PDF لسيرتك الذاتية، اختر من 4 قوالب فاخرة، احصل على رابط مباشر وبطاقة QR، واستخدم الذكاء الاصطناعي لمطابقة الوظائف ATS والتدرب على المقابلات — بدون أي انتظار أو شبكة معقدة.'
                                    : 'Upload your PDF resume, pick from 4 luxury themes, get an instant live URL + ATS PDF + QR card, and beat hiring screens with AI ATS Job Matching and Mock Interviews.',
                                style: const TextStyle(color: Color(0xFFA1A7B8), fontSize: 15, height: 1.55),
                              ),
                              const SizedBox(height: 24),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 330,
                                    child: TextField(
                                      controller: _handleCtrl,
                                      onChanged: (_) => setState(() {}),
                                      style: const TextStyle(color: Colors.white, fontSize: 14),
                                      decoration: InputDecoration(
                                        prefixText: 'connecthub.app/ ',
                                        prefixStyle: const TextStyle(color: Color(0xFF8B92A5), fontSize: 13),
                                        hintText: isAr ? 'اسم-المستخدم' : 'your-handle',
                                        hintStyle: const TextStyle(color: Color(0xFF6B7280)),
                                        filled: true,
                                        fillColor: const Color(0xFF0B0C10),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                          borderSide: const BorderSide(color: Color(0xFF2E313D)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFD4AF37),
                                      foregroundColor: const Color(0xFF0A0A0F),
                                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    ),
                                    onPressed: _openHandleOrApp,
                                    icon: const Icon(Icons.arrow_forward, size: 18),
                                    label: Text(
                                      isAr ? 'احجز رابطك الآن' : 'Claim Your Portfolio',
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ── 3-Step How It Works ─────────────────────────────
                        Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            _stepCard(
                              step: '01',
                              title: isAr ? 'ارفع سيرتك الذاتية PDF' : 'Upload PDF CV',
                              desc: isAr
                                  ? 'يستخرج الذكاء الاصطناعي مشاريعك ومهاراتك وخبراتك بدقة 100% بدون أي تأليف.'
                                  : 'Zero-hallucination Gemini AI extracts your projects, skills, and experience cleanly.',
                            ),
                            _stepCard(
                              step: '02',
                              title: isAr ? 'اختر من 4 قوالب فاخرة' : 'Pick 1 of 4 Themes',
                              desc: isAr
                                  ? 'Titanium وLuxury Dark وBento Grid وTerminal مع ألوان مخصصة ورابط حي فوري.'
                                  : 'Titanium, Luxury Dark, Bento Grid, or Terminal — live URL + ATS PDF + QR card.',
                            ),
                            _stepCard(
                              step: '03',
                              title: isAr ? 'تدرّب على ATS والمقابلات' : 'Ace ATS & Interviews',
                              desc: isAr
                                  ? 'قارن سيرتك بأي إعلان وظيفة وتدرب على أسئلة مقابلات مخصصة لمشاريعك.'
                                  : 'Score your resume against any job description and practice AI mock interviews.',
                            ),
                          ],
                        ),

                        const SizedBox(height: 36),

                        // ── Transparent Pricing (Free vs Pro) ───────────────
                        Text(
                          isAr ? 'الأسعار البسيطة والشفافة' : 'Simple, Solo-Friendly Pricing',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _pricingCard(
                              title: isAr ? 'مجاني (Starter)' : 'Free Starter',
                              price: '\$0',
                              subtitle: isAr ? 'مثالي للطلاب والخريجين' : 'Great for students & fresh grads',
                              features: isAr
                                  ? const [
                                      'موقع بورتفوليو حي (قالب واحد)',
                                      'استخراج تلقائي من السيرة الذاتية PDF',
                                      'بطاقة QR قابلة للمشاركة',
                                      '2 تحليل مطابقة ATS شهرياً',
                                    ]
                                  : const [
                                      'Live portfolio website (1 theme)',
                                      'PDF CV auto-extraction (EN/AR)',
                                      'Shareable ConnectCard + QR',
                                      '2 ATS Job Matcher scans / month',
                                    ],
                              ctaLabel: isAr ? 'ابدأ مجاناً' : 'Start Free',
                              highlighted: false,
                              onTap: () => Navigator.of(context).pushNamed('/app'),
                            ),
                            _pricingCard(
                              title: isAr ? 'باقة Pro للتوظيف' : 'Job-Hunt Pro',
                              price: '\$7/mo  ·  \$19 once',
                              subtitle: isAr ? 'كل ما تحتاجه للحصول على الوظيفة' : 'Everything to land interviews faster',
                              features: isAr
                                  ? const [
                                      'جميع القوالب الأربعة + إزالة العلامة المائية',
                                      'تصدير سيرة ذاتية ATS PDF غير محدود',
                                      'مطابقة وظائف ATS + مدرب مقابلات AI غير محدود',
                                      'مساعد "اسأل البورتفوليو" للموظِفين + خطة 12 أسبوع',
                                    ]
                                  : const [
                                      'All 4 themes + custom accent + no watermark',
                                      'Unlimited ATS-optimized PDF resume exports',
                                      'Unlimited ATS Job Matcher & AI Mock Interviews',
                                      'Ask-My-Portfolio AI + Salary & 12-Week Roadmap',
                                    ],
                              ctaLabel: isAr ? 'احصل على Pro' : 'Get Pro Launch Pass',
                              highlighted: true,
                              onTap: () => _showProPassDialog(isAr),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // ── Viral GitHub README Badge ───────────────────────
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF13151C),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFF262936)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr
                                    ? 'أضف شارة البورتفوليو في GitHub README'
                                    : 'Embed Your Portfolio Badge on GitHub README',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5),
                              ),
                              const SizedBox(height: 6),
                              SelectableText(
                                badgeMarkdown,
                                style: const TextStyle(color: Color(0xFF9CA3AF), fontFamily: 'monospace', fontSize: 12),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFD4AF37),
                                  side: const BorderSide(color: Color(0xFFD4AF37)),
                                ),
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: badgeMarkdown));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('GitHub README Markdown badge copied!')),
                                  );
                                },
                                icon: const Icon(Icons.content_copy, size: 16),
                                label: Text(isAr ? 'نسخ الشارة' : 'Copy Markdown Badge'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stepCard({required String step, required String title, required String desc}) {
    return SizedBox(
      width: 326,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF13151C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF262936)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.w900, fontSize: 13)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            Text(desc, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _pricingCard({
    required String title,
    required String price,
    required String subtitle,
    required List<String> features,
    required String ctaLabel,
    required bool highlighted,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 490,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF13151C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlighted ? const Color(0xFFD4AF37) : const Color(0xFF262936),
            width: highlighted ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 6),
            Text(price, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.w900, fontSize: 24)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12.5)),
            const SizedBox(height: 14),
            ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check, size: 16, color: Color(0xFF10B981)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(f, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                    ],
                  ),
                )),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: highlighted ? const Color(0xFFD4AF37) : const Color(0xFF1E2230),
                  foregroundColor: highlighted ? const Color(0xFF0A0A0F) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onTap,
                child: Text(ctaLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
