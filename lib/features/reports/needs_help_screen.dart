import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../models/report.dart';
import '../../providers/report_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/primary_button.dart';
import 'report_cat_screen.dart';
import 'report_detail_screen.dart';

class NeedsHelpScreen extends StatefulWidget {
  const NeedsHelpScreen({super.key});

  @override
  State<NeedsHelpScreen> createState() => _NeedsHelpScreenState();
}

class _NeedsHelpScreenState extends State<NeedsHelpScreen> {
  void _openReport(Report report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailScreen(report: report),
      ),
    );
  }

  void _reportCat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const ReportCatScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Open reports from Firestore, newest first. The list redraws by itself
    // when a report is added or resolved.
    final reportProvider = context.watch<ReportProvider>();
    final reports = reportProvider.reports;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                children: [
                  // Header
                  const Text('Needs help', style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.tiny),
                  if (!reportProvider.isLoading && reportProvider.error == null)
                    Text(
                      reports.length == 1
                          ? '1 open report'
                          : '${reports.length} open reports',
                      style: AppTextStyles.itemSubtitle,
                    ),
                  const SizedBox(height: AppSpacing.large),
                  const Divider(),
                  // Reports
                  if (reportProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.large),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (reportProvider.error != null)
                    _Message(text: reportProvider.error!)
                  else if (reports.isEmpty)
                    const _Message(text: 'No cats need help right now')
                  else
                    for (final report in reports)
                      _ReportCard(
                        report: report,
                        onTap: () => _openReport(report),
                      ),
                ],
              ),
            ),
            // Action
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: AppSpacing.medium,
              ),
              child: PrimaryButton(label: 'Report a cat', onPressed: _reportCat),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.large),
      child: Center(
        child: Text(
          text,
          style: AppTextStyles.itemSubtitle,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.needsHelp,
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(
                          child: Text(
                            report.summary,
                            style: AppTextStyles.itemTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.tiny),
                    Text(
                      '${report.catName ?? 'Unlisted cat'} · ${report.place}',
                      style: AppTextStyles.itemSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      timeAgo(report.createdAt),
                      style: AppTextStyles.itemSubtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              CatPhoto(photo: report.photoUrl, size: AppSpacing.thumbnail),
            ],
          ),
        ),
      ),
    );
  }
}
