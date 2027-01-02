import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../models/report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
import '../../providers/report_provider.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/primary_button.dart';
import '../cats/cat_profile_screen.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.report});

  final Report report;

  // The latest version of this report from Firestore, or null once it is
  // no longer open (resolved by someone else, for example).
  Report? _liveReport(List<Report> reports) {
    for (final other in reports) {
      if (other.id == report.id) return other;
    }
    return null;
  }

  // The listed cat this report is about, or null for an unlisted cat.
  Cat? _linkedCat(List<Cat> cats) {
    for (final cat in cats) {
      if (cat.id == report.catId) return cat;
    }
    return null;
  }

  Future<void> _confirmResolve(BuildContext context, String uid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Mark this report as resolved?',
          style: AppTextStyles.itemTitle.copyWith(fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'It will be removed from Needs Help.',
          style: AppTextStyles.itemSubtitle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small,
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    // Taken before leaving the screen, so the SnackBar can still be shown.
    final messenger = ScaffoldMessenger.of(context);
    final reports = context.read<ReportProvider>();
    Navigator.pop(context);

    // Not awaited: without a connection Firestore keeps the change and sends
    // it later, so the confirmation is shown right away.
    reports.resolveReport(report, uid).catchError((Object _) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not resolve the report. Try again.'),
          ),
        );
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Report resolved')));
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = context.watch<ReportProvider>();

    if (reportProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (reportProvider.error != null) {
      return _MessageScaffold(text: reportProvider.error!);
    }
    final report = _liveReport(reportProvider.reports);
    if (report == null) {
      return const _MessageScaffold(
        text: 'This report is no longer open. It may have been resolved.',
      );
    }

    final cat = _linkedCat(context.watch<CatProvider>().cats);
    // Only the person who reported it or an admin can resolve a report.
    final auth = context.watch<AuthProvider>();
    final uid = auth.user?.uid;
    final canResolve =
        uid != null && (uid == report.authorUid || auth.isAdmin);
    final photoSize =
        MediaQuery.sizeOf(context).width - AppSpacing.pagePadding * 2;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      'REPORT · ${report.place.toUpperCase()}',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(report.summary, style: AppTextStyles.heading),
                    const SizedBox(height: AppSpacing.medium),
                    CatPhoto(photo: report.photoUrl, size: photoSize),
                    const SizedBox(height: AppSpacing.medium),
                    // Details
                    _DetailRow(
                      label: 'CAT',
                      value: report.catName ?? 'Unlisted cat',
                      onTap: cat == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CatProfileScreen(cat: cat),
                              ),
                            ),
                    ),
                    _DetailRow(label: 'PLACE', value: report.place),
                    _DetailRow(
                      label: 'REPORTED',
                      value: timeAgo(report.createdAt),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    const Text('DESCRIPTION', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.small),
                    Text(report.description, style: AppTextStyles.body),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                ),
              ),
            ),
            // Action
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: canResolve
                  ? PrimaryButton(
                      label: 'Mark as resolved',
                      onPressed: () => _confirmResolve(context, uid),
                    )
                  : const Text(
                      'Only the person who reported this or an admin can '
                      'mark it as resolved.',
                      style: AppTextStyles.itemSubtitle,
                      textAlign: TextAlign.center,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageScaffold extends StatelessWidget {
  const _MessageScaffold({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Text(
            text,
            style: AppTextStyles.itemSubtitle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
            child: Row(
              children: [
                Text(label, style: AppTextStyles.label),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyles.body,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppSpacing.tiny),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}
