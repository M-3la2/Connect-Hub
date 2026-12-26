import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/portfolio_analytics_models.dart';
import '../theme/web_portfolio_theme_preset.dart';

typedef SubmitInquiryCallback = Future<void> Function({
  required String senderName,
  required String senderEmail,
  required PortfolioInquiryType inquiryType,
  required String message,
});

/// Interactive "Hire Me / Coffee Chat" modal shown on public web portfolios.
class HireMeDialog extends StatefulWidget {
  final String recipientName;
  final String? recipientEmail;
  final WebPortfolioPalette palette;
  final SubmitInquiryCallback onSubmit;

  const HireMeDialog({
    super.key,
    required this.recipientName,
    this.recipientEmail,
    required this.palette,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required String recipientName,
    String? recipientEmail,
    required WebPortfolioPalette palette,
    required SubmitInquiryCallback onSubmit,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => HireMeDialog(
        recipientName: recipientName,
        recipientEmail: recipientEmail,
        palette: palette,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<HireMeDialog> createState() => _HireMeDialogState();
}

class _HireMeDialogState extends State<HireMeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  PortfolioInquiryType _selectedType = PortfolioInquiryType.hire;
  bool _submitting = false;
  bool _submitted = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      await widget.onSubmit(
        senderName: _nameController.text.trim(),
        senderEmail: _emailController.text.trim(),
        inquiryType: _selectedType,
        message: _messageController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _submitted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;

    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _submitted ? _buildSuccessState(p) : _buildFormState(p),
        ),
      ),
    );
  }

  Widget _buildSuccessState(WebPortfolioPalette p) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: p.accent.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, color: p.accent, size: 30),
        ),
        const SizedBox(height: 16),
        Text(
          'Inquiry Sent!',
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your ${_selectedType.label.toLowerCase()} message has been delivered to ${widget.recipientName}\'s ConnectHub inbox.',
          textAlign: TextAlign.center,
          style: TextStyle(color: p.textSecondary, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.recipientEmail != null && widget.recipientEmail!.trim().isNotEmpty) ...[
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.textPrimary,
                  side: BorderSide(color: p.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final uri = Uri(
                    scheme: 'mailto',
                    path: widget.recipientEmail!.trim(),
                    queryParameters: {
                      'subject': '${_selectedType.label} — ${_nameController.text.trim()}',
                      'body': _messageController.text.trim(),
                    },
                  );
                  await launchUrl(uri);
                },
                icon: const Icon(Icons.email_outlined, size: 16),
                label: const Text('Also Email'),
              ),
              const SizedBox(width: 12),
            ],
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.isDark ? const Color(0xFF090909) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormState(WebPortfolioPalette p) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connect with ${widget.recipientName}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Send a hiring inquiry, freelance brief, or coffee chat invite.',
                        style: TextStyle(color: p.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: p.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PortfolioInquiryType.values.map((type) {
                final selected = type == _selectedType;
                return ChoiceChip(
                  label: Text(type.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedType = type),
                  selectedColor: p.accent.withValues(alpha: 0.2),
                  backgroundColor: p.card,
                  side: BorderSide(color: selected ? p.accent : p.border),
                  labelStyle: TextStyle(
                    color: selected ? p.accent : p.textSecondary,
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: p.textPrimary, fontSize: 14),
              decoration: _inputDecoration(p, 'Your Name', 'Jane Doe'),
              validator: (v) {
                final clean = v?.trim() ?? '';
                if (clean.isEmpty) return 'Please enter your name';
                if (clean.length > 100) return 'Name must be 100 characters or less';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(color: p.textPrimary, fontSize: 14),
              decoration: _inputDecoration(p, 'Your Email', 'jane@company.com'),
              validator: (v) {
                final clean = v?.trim() ?? '';
                if (clean.isEmpty || !clean.contains('@') || !clean.contains('.')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              maxLines: 4,
              style: TextStyle(color: p.textPrimary, fontSize: 14),
              decoration: _inputDecoration(
                p,
                'Message',
                'Tell them about the role, project scope, or topic for a coffee chat...',
              ),
              validator: (v) {
                final clean = v?.trim() ?? '';
                if (clean.length < 5) return 'Please write at least 5 characters';
                if (clean.length > 1500) return 'Message must be 1500 characters or less';
                return null;
              },
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.isDark ? const Color(0xFF090909) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _submitting ? null : _handleSubmit,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, size: 17),
                label: Text(
                  _submitting ? 'Sending...' : 'Send ${_selectedType.label}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(WebPortfolioPalette p, String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: p.textSecondary, fontSize: 13),
      hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
      filled: true,
      fillColor: p.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.accent, width: 1.5),
      ),
    );
  }
}
