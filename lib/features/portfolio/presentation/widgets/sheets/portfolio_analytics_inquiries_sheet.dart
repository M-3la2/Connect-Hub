import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/web_portfolio/models/portfolio_analytics_models.dart';
import 'package:connecthub/web_portfolio/services/web_portfolio_engagement_service.dart';

/// Opens the owner's Portfolio Analytics & Hire Me Inquiries bottom sheet.
Future<void> showPortfolioAnalyticsAndInquiriesSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.82,
      child: _PortfolioInsightsSheetBody(
        user: user,
        onShowSnack: onShowSnack,
      ),
    ),
  );
}

class _PortfolioInsightsSheetBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _PortfolioInsightsSheetBody({
    required this.user,
    required this.onShowSnack,
  });

  @override
  State<_PortfolioInsightsSheetBody> createState() => _PortfolioInsightsSheetBodyState();
}

class _PortfolioInsightsSheetBodyState extends State<_PortfolioInsightsSheetBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _service = WebPortfolioEngagementService();

  bool _loading = true;
  String? _portfolioDocId;
  String? _error;
  PortfolioAnalyticsSummary _summary = const PortfolioAnalyticsSummary();
  List<PortfolioInquiry> _inquiries = const [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final docId = await _service.resolveOwnerPortfolioDocId(widget.user.uid);
      if (docId == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _portfolioDocId = null;
          });
        }
        return;
      }

      final results = await Future.wait([
        _service.fetchAnalyticsSummary(docId),
        _service.fetchInquiries(docId),
      ]);

      if (mounted) {
        setState(() {
          _portfolioDocId = docId;
          _summary = results[0] as PortfolioAnalyticsSummary;
          _inquiries = results[1] as List<PortfolioInquiry>;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _updateInquiryStatus(PortfolioInquiry inquiry, String status) async {
    if (_portfolioDocId == null) return;
    try {
      await _service.updateInquiryStatus(
        portfolioDocId: _portfolioDocId!,
        inquiryId: inquiry.id,
        status: status,
      );
      await _loadData();
    } catch (e) {
      widget.onShowSnack('Could not update inquiry: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _inquiries.where((i) => i.isNew).length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Portfolio Insights',
                    style: TextStyle(
                      color: kPortfolioTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _loadData,
                  icon: Icon(Icons.refresh_rounded, color: kPortfolioTextSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              indicatorColor: kPortfolioAccent,
              labelColor: kPortfolioAccent,
              unselectedLabelColor: kPortfolioTextMuted,
              tabs: [
                const Tab(text: 'Analytics'),
                Tab(text: unreadCount > 0 ? 'Inquiries ($unreadCount)' : 'Inquiries'),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
                          ),
                        )
                      : _portfolioDocId == null
                          ? Center(
                              child: Text(
                                'Publish your web portfolio first to track visitors and receive Hire Me inquiries.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13.5),
                              ),
                            )
                          : TabBarView(
                              controller: _tabController,
                              children: [
                                _buildAnalyticsTab(),
                                _buildInquiriesTab(),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return ListView(
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _statCard('Total Views', '${_summary.totalViews}', Icons.visibility_outlined, const Color(0xFF6366F1)),
            _statCard('Last 7 Days', '${_summary.viewsLast7Days}', Icons.trending_up_rounded, const Color(0xFF10B981)),
            _statCard('Project Clicks', '${_summary.projectClicks}', Icons.rocket_launch_outlined, const Color(0xFFF59E0B)),
            _statCard('Hire & CV Clicks', '${_summary.hireClicks + _summary.cvDownloads}', Icons.work_outline_rounded, const Color(0xFFEC4899)),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Top Clicked Projects',
          style: TextStyle(
            color: kPortfolioTextPrimary,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        if (_summary.topProjects.isEmpty)
          Text(
            'No project clicks recorded yet. Share your portfolio link to start seeing engagement.',
            style: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
          )
        else
          ..._summary.topProjects.entries.map((entry) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ),
                    Text(
                      '${entry.value} clicks',
                      style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildInquiriesTab() {
    if (_inquiries.isEmpty) {
      return Center(
        child: Text(
          'No Hire Me or Coffee Chat inquiries yet.\nVisitors can message you directly from your public web portfolio.',
          textAlign: TextAlign.center,
          style: TextStyle(color: kPortfolioTextMuted, fontSize: 13.5, height: 1.5),
        ),
      );
    }

    final dateFmt = DateFormat('MMM d, h:mm a');

    return ListView.separated(
      itemCount: _inquiries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final inq = _inquiries[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: inq.isNew ? kPortfolioAccent.withValues(alpha: 0.6) : AppColors.glassBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      inq.senderName,
                      style: TextStyle(
                        color: kPortfolioTextPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: kPortfolioAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      inq.inquiryType.label,
                      style: TextStyle(color: kPortfolioAccent, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${inq.senderEmail}${inq.createdAt != null ? ' • ${dateFmt.format(inq.createdAt!)}' : ''}',
                style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5),
              ),
              const SizedBox(height: 8),
              Text(
                inq.message,
                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (inq.isNew)
                    TextButton.icon(
                      onPressed: () => _updateInquiryStatus(inq, 'read'),
                      icon: const Icon(Icons.done_rounded, size: 16),
                      label: const Text('Mark Read'),
                    ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      final uri = Uri(
                        scheme: 'mailto',
                        path: inq.senderEmail,
                        queryParameters: {'subject': 'Re: ${inq.inquiryType.label} via ConnectHub'},
                      );
                      await launchUrl(uri);
                      await _updateInquiryStatus(inq, 'replied');
                    },
                    icon: const Icon(Icons.reply_rounded, size: 15),
                    label: const Text('Reply', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: kPortfolioTextPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
            ],
          ),
        ],
      ),
    );
  }
}
