import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/data/models/certificate_model.dart';
import 'package:connecthub/features/portfolio/data/models/education_model.dart';
import 'package:connecthub/features/portfolio/data/models/experience_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/services/ats_resume_pdf_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

void showExportPdfSheet({
  required BuildContext context,
  required UserModel user,
  required bool isCurrentUser,
  required Function(String, {required bool isError}) onShowSnack,
  required VoidCallback onGenerateWebsiteFirst,
}) {
  bool generating = false;

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEC4899).withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: Color(0xFFEC4899),
                  size: 24,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Export ATS-Friendly PDF Resume',
                style: TextStyle(
                  color: kPortfolioTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Generates a clean, single-column ATS resume directly from your verified ConnectHub profile, experience, projects, education, and certificates.',
                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.45),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor:
                        AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  icon: generating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    generating ? 'Generating ATS PDF...' : 'Generate & Share ATS PDF',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onPressed: generating
                      ? null
                      : () async {
                          setModalState(() => generating = true);
                          try {
                            final db = FirebaseFirestore.instance;
                            final results = await Future.wait([
                              db.collection('users').doc(user.uid).collection('projects').get(),
                              db.collection('users').doc(user.uid).collection('experience').get(),
                              db.collection('users').doc(user.uid).collection('education').get(),
                              db.collection('users').doc(user.uid).collection('certificates').get(),
                            ]);

                            final projects = results[0].docs.map(ProjectModel.fromDoc).toList();
                            final experiences = results[1].docs.map(ExperienceModel.fromDoc).toList();
                            final educations = results[2].docs.map(EducationModel.fromDoc).toList();
                            final certificates = results[3].docs.map(CertificateModel.fromDoc).toList();

                            await AtsResumePdfService.shareOrDownloadResume(
                              user: user,
                              projects: projects,
                              experiences: experiences,
                              educations: educations,
                              certificates: certificates,
                            );

                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            setModalState(() => generating = false);
                            onShowSnack('Failed to generate PDF: $e', isError: true);
                          }
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
