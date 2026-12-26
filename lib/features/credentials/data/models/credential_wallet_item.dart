/// Credly / Open Badges-style Verifiable Digital Credential item.
class CredentialWalletItem {
  final String id;
  final String title;
  final String issuer;
  final String category; // Certificate | Skill Badge
  final String verificationCode;
  final DateTime issuedAt;
  final DateTime? expiresAt;
  final List<String> verifiedSkills;

  const CredentialWalletItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.category,
    required this.verificationCode,
    required this.issuedAt,
    this.expiresAt,
    this.verifiedSkills = const [],
  });

  bool isActiveAt(DateTime now) {
    if (expiresAt == null) return true;
    return expiresAt!.isAfter(now);
  }

  String verificationUrl(String baseUrl) {
    final clean = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return '$clean/verify/$verificationCode';
  }

  /// Generates a deterministic, human-readable Open Badge verification ID.
  static String buildVerificationCode({
    required String uid,
    required String title,
    required String issuer,
  }) {
    final raw = '$uid|$title|$issuer'.toUpperCase();
    int hash = 0;
    for (final unit in raw.codeUnits) {
      hash = ((hash * 31) + unit) & 0x7FFFFFFF;
    }
    final hex = hash.toRadixString(16).toUpperCase().padLeft(8, '0');
    return 'CH-OB3-$hex';
  }
}
