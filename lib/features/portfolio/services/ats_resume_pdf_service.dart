import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/data/models/experience_model.dart';
import 'package:connecthub/features/portfolio/data/models/education_model.dart';
import 'package:connecthub/features/portfolio/data/models/certificate_model.dart';

/// Generates a clean, single-column, ATS-parseable PDF resume directly
/// from a user's verified ConnectHub portfolio data.
class AtsResumePdfService {
  static final DateFormat _monthYear = DateFormat('MMM yyyy');

  /// Builds raw PDF bytes using standard built-in Helvetica fonts so it works
  /// offline across mobile, desktop, and web and parses cleanly in ATS systems.
  static Future<Uint8List> buildResumePdfBytes({
    required UserModel user,
    List<ProjectModel> projects = const [],
    List<ExperienceModel> experiences = const [],
    List<EducationModel> educations = const [],
    List<CertificateModel> certificates = const [],
  }) async {
    final doc = pw.Document(
      title: '${user.name} - Resume',
      author: user.name,
      creator: 'ConnectHub',
    );

    final visibleProjects = projects.where((p) => p.isVisible).toList();
    final visibleExperiences = experiences.where((e) => e.isVisible).toList();
    final visibleEducations = educations.where((e) => e.isVisible).toList();
    final visibleCertificates = certificates.where((c) => c.isVisible).toList();

    final contactParts = <String>[
      if (user.email.trim().isNotEmpty) user.email.trim(),
      if (user.phone != null && user.phone!.trim().isNotEmpty) user.phone!.trim(),
      if (user.location != null && user.location!.trim().isNotEmpty) user.location!.trim(),
      if (user.websiteUrl != null && user.websiteUrl!.trim().isNotEmpty) user.websiteUrl!.trim(),
      if (user.socialLinks.linkedin != null && user.socialLinks.linkedin!.trim().isNotEmpty)
        user.socialLinks.linkedin!.trim(),
      if (user.socialLinks.github != null && user.socialLinks.github!.trim().isNotEmpty)
        user.socialLinks.github!.trim(),
    ];

    final summaryText = (user.about != null && user.about!.trim().isNotEmpty)
        ? user.about!.trim()
        : (user.bio != null && user.bio!.trim().isNotEmpty ? user.bio!.trim() : null);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 34),
        build: (context) {
          final widgets = <pw.Widget>[
            // ── Header ──────────────────────────────────────────────────────
            pw.Text(
              user.name.trim().isNotEmpty ? user.name.trim() : 'Professional Resume',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey900,
              ),
            ),
            if (user.headline != null && user.headline!.trim().isNotEmpty) ...[
              pw.SizedBox(height: 3),
              pw.Text(
                user.headline!.trim(),
                style: pw.TextStyle(
                  fontSize: 11.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
              ),
            ],
            if (contactParts.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text(
                contactParts.join('  |  '),
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.grey700,
                ),
              ),
            ],
            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColors.grey400, thickness: 0.8),
          ];

          // ── Summary ───────────────────────────────────────────────────────
          if (summaryText != null) {
            widgets.addAll([
              _sectionHeader('PROFESSIONAL SUMMARY'),
              pw.Text(
                summaryText,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5, color: PdfColors.grey900),
              ),
            ]);
          }

          // ── Skills ────────────────────────────────────────────────────────
          if (user.skills.isNotEmpty) {
            widgets.addAll([
              _sectionHeader('SKILLS'),
              pw.Text(
                user.skills.join(', '),
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5, color: PdfColors.grey900),
              ),
            ]);
          }

          // ── Work Experience ───────────────────────────────────────────────
          if (visibleExperiences.isNotEmpty) {
            widgets.add(_sectionHeader('EXPERIENCE'));
            for (final exp in visibleExperiences) {
              final dateRange = _formatDateRange(exp.startDate, exp.endDate, exp.isCurrent);
              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                            child: pw.Text(
                              '${exp.role} - ${exp.company}',
                              style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey900,
                              ),
                            ),
                          ),
                          if (dateRange.isNotEmpty)
                            pw.Text(
                              dateRange,
                              style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                            ),
                        ],
                      ),
                      if (exp.location != null && exp.location!.trim().isNotEmpty)
                        pw.Text(
                          exp.location!.trim(),
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                        ),
                      if (exp.description.trim().isNotEmpty) ...[
                        pw.SizedBox(height: 3),
                        pw.Text(
                          exp.description.trim(),
                          style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 2.2),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }
          }

          // ── Projects ──────────────────────────────────────────────────────
          if (visibleProjects.isNotEmpty) {
            widgets.add(_sectionHeader('PROJECTS'));
            for (final project in visibleProjects) {
              final link = (project.projectUrl?.trim().isNotEmpty == true)
                  ? project.projectUrl!.trim()
                  : (project.githubUrl?.trim().isNotEmpty == true ? project.githubUrl!.trim() : null);

              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                            child: pw.Text(
                              project.title,
                              style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey900,
                              ),
                            ),
                          ),
                          if (project.technologies.isNotEmpty)
                            pw.Text(
                              project.technologies.take(5).join(', '),
                              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                            ),
                        ],
                      ),
                      if (project.description.trim().isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          project.description.trim(),
                          style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 2.2),
                        ),
                      ],
                      if (link != null) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          link,
                          style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.blueGrey700),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }
          }

          // ── Education ─────────────────────────────────────────────────────
          if (visibleEducations.isNotEmpty) {
            widgets.add(_sectionHeader('EDUCATION'));
            for (final edu in visibleEducations) {
              final dateRange = _formatDateRange(edu.startDate, edu.endDate, edu.endDate == null);
              final degreeLine = [
                edu.degree,
                if (edu.fieldOfStudy != null && edu.fieldOfStudy!.trim().isNotEmpty)
                  edu.fieldOfStudy!.trim(),
              ].join(' in ');

              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              edu.institution,
                              style: pw.TextStyle(
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey900,
                              ),
                            ),
                            pw.Text(
                              degreeLine,
                              style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey800),
                            ),
                          ],
                        ),
                      ),
                      if (dateRange.isNotEmpty)
                        pw.Text(
                          dateRange,
                          style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                        ),
                    ],
                  ),
                ),
              );
            }
          }

          // ── Certifications ────────────────────────────────────────────────
          if (visibleCertificates.isNotEmpty) {
            widgets.add(_sectionHeader('CERTIFICATIONS'));
            for (final cert in visibleCertificates) {
              final issued = cert.issueDate != null ? _monthYear.format(cert.issueDate!) : '';
              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          '${cert.title} - ${cert.issuingOrganization}',
                          style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey900),
                        ),
                      ),
                      if (issued.isNotEmpty)
                        pw.Text(
                          issued,
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                        ),
                    ],
                  ),
                ),
              );
            }
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  /// Opens the platform-native PDF share/download dialog (mobile share sheet or web download).
  static Future<void> shareOrDownloadResume({
    required UserModel user,
    List<ProjectModel> projects = const [],
    List<ExperienceModel> experiences = const [],
    List<EducationModel> educations = const [],
    List<CertificateModel> certificates = const [],
  }) async {
    final bytes = await buildResumePdfBytes(
      user: user,
      projects: projects,
      experiences: experiences,
      educations: educations,
      certificates: certificates,
    );
    final safeName = user.name
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final fileName = '${safeName.isEmpty ? 'ConnectHub' : safeName}_ATS_Resume.pdf';

    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  static pw.Widget _sectionHeader(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 12, bottom: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 1.0,
              color: PdfColors.grey800,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Divider(color: PdfColors.grey300, thickness: 0.6),
        ],
      ),
    );
  }

  static String _formatDateRange(DateTime? start, DateTime? end, bool isCurrent) {
    if (start == null && end == null) return '';
    final startStr = start != null ? _monthYear.format(start) : '';
    final endStr = isCurrent ? 'Present' : (end != null ? _monthYear.format(end) : '');
    if (startStr.isNotEmpty && endStr.isNotEmpty) return '$startStr - $endStr';
    return startStr.isNotEmpty ? startStr : endStr;
  }
}
