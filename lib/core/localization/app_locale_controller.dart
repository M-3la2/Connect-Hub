import 'package:flutter/material.dart';

/// Lightweight EN / AR (RTL) localization controller for ConnectHub.
class AppLocaleController {
  AppLocaleController._();

  static final ValueNotifier<Locale> locale = ValueNotifier<Locale>(const Locale('en'));

  static bool get isArabic => locale.value.languageCode == 'ar';

  static void toggleLanguage() {
    locale.value = isArabic ? const Locale('en') : const Locale('ar');
  }

  static void setLocale(String code) {
    locale.value = Locale(code == 'ar' ? 'ar' : 'en');
  }

  static TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static const Map<String, Map<String, String>> _strings = {
    'career_hub': {'en': 'Career Hub', 'ar': 'مركز المسار المهني'},
    'career_hub_sub': {
      'en': 'All your portfolio, AI career, community & hiring tools in one place',
      'ar': 'جميع أدوات البورتفوليو والذكاء الاصطناعي والمجتمع والتوظيف في مكان واحد',
    },
    'sec_portfolio': {'en': 'Portfolio Studio', 'ar': 'استوديو البورتفوليو'},
    'sec_ai': {'en': 'AI Career Suite', 'ar': 'أدوات الذكاء الاصطناعي'},
    'sec_community': {'en': 'Community & Launchpad', 'ar': 'المجتمع ومنصة الإطلاق'},
    'sec_jobs': {'en': 'Jobs, Growth & Verification', 'ar': 'الوظائف والنمو والتوثيق'},
    'customize_theme': {'en': 'Web Themes', 'ar': 'قوالب الموقع'},
    'analytics': {'en': 'Analytics & Inquiries', 'ar': 'الإحصائيات والرسائل'},
    'connect_card': {'en': 'ConnectCard + QR', 'ar': 'بطاقة التواصل + QR'},
    'export_pdf': {'en': 'ATS PDF Resume', 'ar': 'تصدير سيرة ذاتية PDF'},
    'github_import': {'en': 'GitHub Import', 'ar': 'استيراد GitHub'},
    'ats_matcher': {'en': 'ATS Job Matcher', 'ar': 'مطابقة الوظائف ATS'},
    'interview_coach': {'en': 'AI Interview Coach', 'ar': 'مدرب المقابلات بالذكاء'},
    'growth_hub': {'en': 'Score, Salary & Roadmap', 'ar': 'التقييم والراتب والخطة'},
    'launchpad': {'en': 'Project Launchpad', 'ar': 'منصة إطلاق المشاريع'},
    'squads': {'en': 'Topic Squads', 'ar': 'مجموعات التخصص'},
    'team_finder': {'en': 'Hackathon Team Finder', 'ar': 'البحث عن فريق هاكاثون'},
    'smart_match': {'en': 'Weekly 1:1 Match', 'ar': 'تعارف أسبوعي ذكي'},
    'company_lounge': {'en': 'Anonymous Lounge', 'ar': 'منتدى الشركات الموثق'},
    'jobs_board': {'en': 'Startup Jobs Board', 'ar': 'لوحة وظائف الشركات'},
    'services': {'en': 'Mentorship & Services', 'ar': 'الإرشاد والخدمات'},
    'blog': {'en': 'Tech Blog & Newsletter', 'ar': 'المدونة والنشرة التقنية'},
    'assessments': {'en': 'Skill Assessments', 'ar': 'اختبارات المهارات الموثقة'},
    'verification': {'en': 'Verification & Endorsements', 'ar': 'توثيق العمل والتزكيات'},
    'bounties': {'en': 'Open-Source Bounties', 'ar': 'مكافآت المصادر المفتوحة'},
    'app_tracker': {'en': 'Application Pipeline', 'ar': 'متابعة طلبات الوظائف'},
    'skill_trees': {'en': 'Visual Skill Trees', 'ar': 'شجرة المهارات التفاعلية'},
    'events': {'en': 'Tech Events & QR Pass', 'ar': 'الفعاليات وتذاكر QR'},
    'startups': {'en': 'Startup Directory', 'ar': 'دليل الشركات الناشئة'},
    'shortlists': {'en': 'Recruiter Shortlists', 'ar': 'قوائم مقارنة المرشحين'},
    'referrals': {'en': 'Employee Referrals', 'ar': 'توصيات الموظفين'},
    'storefront': {'en': 'Digital Storefront', 'ar': 'المتجر الرقمي'},
    'seo_studio': {'en': 'SEO & Social Preview', 'ar': 'تحسين SEO والمعاينة'},
    'outreach': {'en': 'AI Cold Outreach', 'ar': 'رسائل التواصل بالذكاء'},
    'invoice_pdf': {'en': 'Invoice & Proposal PDF', 'ar': 'فواتير وعروض العمل PDF'},
    'now_status': {'en': 'Live /now Status', 'ar': 'حالة التركيز الحالية'},
    'daily_challenge': {'en': 'Daily Challenge', 'ar': 'تحدي الهندسة اليومي'},
    'alumni_hub': {'en': 'University & Alumni', 'ar': 'شبكة الجامعات والخريجين'},
    'milestones': {'en': 'Build-in-Public Feed', 'ar': 'إنجازات البناء العلني'},
    'availability_sponsor': {'en': 'Availability & Sponsor', 'ar': 'التفرغ والدعم المالي'},
    'mentorship': {'en': '1:1 Mentorship', 'ar': 'الإرشاد الفردي 1:1'},
    'comp_comparator': {'en': 'Total Comp & Offers', 'ar': 'مقارنة الرواتب والأسهم'},
    'testimonials': {'en': 'Project Testimonials', 'ar': 'شهادات العملاء الموثقة'},
    'booking_links': {'en': 'Booking Links', 'ar': 'روابط حجز الاجتماعات'},
    'credential_wallet': {'en': 'Credential Wallet', 'ar': 'محفظة الشهادات الموثقة'},
    'priority_dm': {'en': 'Priority DM Inbox', 'ar': 'الرسائل ذات الأولوية'},
    'scope_estimator': {'en': 'Scope Estimator', 'ar': 'حاسبة تكلفة المشاريع'},
    'career_crm': {'en': 'Personal Career CRM', 'ar': 'إدارة العلاقات المهنية'},
    'uses_stack': {'en': 'My /uses & AI Stack', 'ar': 'أدواتي ومعداتي التقنية'},
    'speaker_kit': {'en': 'Speaker Kit & CFPs', 'ar': 'ملف المتحدث والمؤتمرات'},
    'mrr_traction': {'en': 'MRR & Traction', 'ar': 'لوحة إيرادات المشاريع'},
    'audio_rooms': {'en': 'Audio Rooms & AMAs', 'ar': 'غرف الصوت والندوات'},
    'company_pages': {'en': 'Companies & Coffee', 'ar': 'الشركات ولقاءات القهوة'},
    'social_pro': {'en': 'InMail, Collab & Flex', 'ar': 'الرسائل والمقالات والمرونة'},
    'dev_proof': {'en': 'Dev Proof, Q&A & Elo', 'ar': 'إثبات المطورين والمسابقات'},
    'design_studio': {'en': 'Design & Domain Studio', 'ar': 'استوديو التصميم والدومين'},
    'freelance_ops': {'en': 'Milestones, SOW & FMS', 'ar': 'العقود والدفعات والساعات'},
    'ats_suite': {'en': 'Recruiter ATS Suite', 'ar': 'نظام التوظيف والمقابلات'},
    'creator_economy': {'en': 'Courses, Tiers & RSS', 'ar': 'الدورات والبودكاست والعضويات'},
    'mobile_ai': {'en': 'Voice, NFC, OCR & Translate', 'ar': 'الصوت وNFC والترجمة الفورية'},
    'trust_center': {'en': 'Trust, Privacy & Demo', 'ar': 'الخصوصية والتكاملات والبيانات'},
  };

  static String t(String key, {bool? arabicOverride}) {
    final useAr = arabicOverride ?? isArabic;
    final entry = _strings[key];
    if (entry == null) return key;
    return entry[useAr ? 'ar' : 'en'] ?? entry['en'] ?? key;
  }
}
