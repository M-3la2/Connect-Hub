import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';
import 'package:connecthub/core/config/portfolio_config.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/credentials/data/models/credential_wallet_item.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Credly-style Open Badges Digital Credential Wallet with QR verification cards.
class CredentialWalletView extends StatelessWidget {
  final UserModel user;

  const CredentialWalletView({super.key, required this.user});

  Future<List<CredentialWalletItem>> _loadCredentials() async {
    final fs = FirebaseFirestore.instance;
    final certsSnap = await fs.collection('users').doc(user.uid).collection('certificates').get();
    final badgesSnap = await fs.collection('users').doc(user.uid).collection('skill_badges').get();

    final items = <CredentialWalletItem>[];
    for (final doc in certsSnap.docs) {
      final d = doc.data();
      final title = (d['title'] ?? 'Certificate').toString();
      final issuer = (d['issuingOrganization'] ?? d['issuer'] ?? 'Issuer').toString();
      final issueTs = d['issueDate'];
      final expTs = d['expirationDate'];
      items.add(CredentialWalletItem(
        id: doc.id,
        title: title,
        issuer: issuer,
        category: 'Certificate',
        verificationCode: (d['credentialId']?.toString().trim().isNotEmpty == true)
            ? d['credentialId'].toString().trim()
            : CredentialWalletItem.buildVerificationCode(uid: user.uid, title: title, issuer: issuer),
        issuedAt: issueTs is Timestamp ? issueTs.toDate() : DateTime.now(),
        expiresAt: expTs is Timestamp ? expTs.toDate() : null,
      ));
    }

    for (final doc in badgesSnap.docs) {
      final d = doc.data();
      final title = '${d['skill'] ?? 'Skill'} (${d['tier'] ?? 'Verified'})';
      final issuedTs = d['earnedAt'];
      items.add(CredentialWalletItem(
        id: doc.id,
        title: title,
        issuer: 'ConnectHub Skill Assessment',
        category: 'Skill Badge',
        verificationCode: (d['credentialCode'] ??
                CredentialWalletItem.buildVerificationCode(
                    uid: user.uid, title: title, issuer: 'ConnectHub'))
            .toString(),
        issuedAt: issuedTs is Timestamp ? issuedTs.toDate() : DateTime.now(),
        verifiedSkills: [if (d['skill'] != null) d['skill'].toString()],
      ));
    }
    return items;
  }

  void _showVerifyModal(BuildContext context, CredentialWalletItem item) {
    final verifyUrl = item.verificationUrl(PortfolioConfig.baseUrl);
    final qrCode = QrCode.fromData(data: verifyUrl, errorCorrectLevel: QrErrorCorrectLevel.M);
    final qrImage = QrImage(qrCode);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(item.title, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: CustomPaint(
                size: const Size(150, 150),
                painter: _MiniQrPainter(qrImage),
              ),
            ),
            const SizedBox(height: 12),
            Text('Issuer: ${item.issuer}', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
            const SizedBox(height: 4),
            SelectableText(
              item.verificationCode,
              style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: verifyUrl));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Verification link copied!')),
              );
            },
            child: const Text('Copy Verify URL'),
          ),
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Credential Wallet', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: FutureBuilder<List<CredentialWalletItem>>(
        future: _loadCredentials(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? const [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Add certificates or pass a ConnectHub Skill Assessment to populate your Open Badges Credential Wallet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13.5),
                ),
              ),
            );
          }

          final now = DateTime.now();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final c = items[i];
              final active = c.isActiveAt(now);
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.verified_user_rounded, color: kPortfolioAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(c.title,
                              style: TextStyle(
                                  color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: (active ? const Color(0xFF10B981) : Colors.orangeAccent)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            active ? 'Active' : 'Expired',
                            style: TextStyle(
                              color: active ? const Color(0xFF10B981) : Colors.orangeAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${c.issuer} · ${c.category}',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text('ID: ${c.verificationCode}',
                            style: TextStyle(
                                color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 12)),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () => _showVerifyModal(context, c),
                          icon: const Icon(Icons.qr_code_rounded, size: 16),
                          label: const Text('Verify QR'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MiniQrPainter extends CustomPainter {
  final QrImage qrImage;
  _MiniQrPainter(this.qrImage);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final moduleCount = qrImage.moduleCount;
    final cell = size.width / moduleCount;
    for (int r = 0; r < moduleCount; r++) {
      for (int c = 0; c < moduleCount; c++) {
        if (qrImage.isDark(r, c)) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniQrPainter oldDelegate) => false;
}
