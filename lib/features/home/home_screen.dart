import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/placeholder_data.dart';
import '../../models/cat.dart';
import '../../models/report.dart';
import '../../models/station.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/station_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/hours_text.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';
import '../cats/cat_profile_screen.dart';
import '../profile/profile_screen.dart';
import '../reports/report_cat_screen.dart';
import '../reports/report_detail_screen.dart';
import '../sightings/new_sighting_screen.dart';
import '../stations/station_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onSeeAllReports});

  final VoidCallback onSeeAllReports;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _open(Widget screen, {bool fullscreenDialog = false}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: fullscreenDialog,
        builder: (context) => screen,
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  void _openReport(Report report) {
    _open(ReportDetailScreen(report: report));
  }

  // How long a station has waited for its oldest refill. A station that was
  // never refilled comes first.
  int _waitingHours(Station station) {
    if (station.lastFoodAt == null || station.lastWaterAt == null) {
      return 1 << 30;
    }
    return max(station.foodHours, station.waterHours);
  }

  @override
  Widget build(BuildContext context) {
    final firstName = context.watch<AuthProvider>().firstName;

    // Live data from Firestore through the providers. Home redraws by itself
    // when any of them changes.
    final reportProvider = context.watch<ReportProvider>();
    final stationProvider = context.watch<StationProvider>();
    final catProvider = context.watch<CatProvider>();

    // Open reports, newest first (already sorted by ReportService).
    final reports = reportProvider.reports;
    final stations = [...stationProvider.stations]
      ..sort((a, b) => _waitingHours(b).compareTo(_waitingHours(a)));
    final cats =
        catProvider.cats.where((cat) => cat.lastSeenAt != null).toList()
          ..sort((a, b) => b.lastSeenAt!.compareTo(a.lastSeenAt!));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          orgName.toUpperCase(),
                          style: AppTextStyles.label,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _open(const ProfileScreen()),
                        child: CircleAvatar(
                          backgroundColor: AppColors.divider,
                          foregroundColor: AppColors.textPrimary,
                          child: firstName.isEmpty
                              ? const Icon(Icons.person_outline, size: 20)
                              : Text(firstName[0]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    firstName.isEmpty ? 'Hello.' : 'Hello, $firstName.',
                    style: AppTextStyles.title,
                  ),
                  const SizedBox(height: AppSpacing.large),
                  // Needs help
                  SectionHeader(
                    label: 'Needs help',
                    trailing: TextButton(
                      onPressed: widget.onSeeAllReports,
                      child: Text('All ${reports.length}'),
                    ),
                  ),
                  if (reportProvider.isLoading)
                    const _SectionLoading()
                  else if (reportProvider.error != null)
                    _SectionMessage(text: reportProvider.error!)
                  else if (reports.isEmpty)
                    const _SectionMessage(text: 'No cats need help right now')
                  else
                    for (final report in reports.take(3))
                      _ReportRow(
                        report: report,
                        onTap: () => _openReport(report),
                      ),
                  const SizedBox(height: AppSpacing.large),
                  // Check next
                  const SectionHeader(
                    label: 'Check next',
                    trailing: Text(
                      'Since last refill',
                      style: AppTextStyles.itemSubtitle,
                    ),
                  ),
                  if (stationProvider.isLoading)
                    const _SectionLoading()
                  else if (stationProvider.error != null)
                    _SectionMessage(text: stationProvider.error!)
                  else if (stations.isEmpty)
                    const _SectionMessage(text: 'No feeding stations yet')
                  else
                    for (final station in stations.take(3))
                      _StationRow(
                        station: station,
                        onTap: () =>
                            _open(StationDetailScreen(station: station)),
                      ),
                  const SizedBox(height: AppSpacing.large),
                  // Recently seen
                  const SectionHeader(label: 'Recently seen'),
                  const SizedBox(height: AppSpacing.small),
                  if (catProvider.isLoading)
                    const _SectionLoading()
                  else if (catProvider.error != null)
                    _SectionMessage(text: catProvider.error!)
                  else if (cats.isEmpty)
                    const _SectionMessage(text: 'No sightings yet')
                  else
                    SizedBox(
                      height: AppSpacing.photoTile,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: min(cats.length, 10),
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: AppSpacing.small),
                        itemBuilder: (context, index) => GestureDetector(
                          onTap: () => _open(CatProfileScreen(cat: cats[index])),
                          child: CatPhoto(
                            photo: cats[index].photoUrl,
                            size: AppSpacing.photoTile,
                          ),
                        ),
                      ),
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
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Log a sighting',
                      onPressed: () => _open(const NewSightingScreen()),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  TextButton(
                    onPressed: () =>
                        _open(const ReportCatScreen(), fullscreenDialog: true),
                    child: const Text(
                      'Report a cat',
                      style: TextStyle(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _SectionMessage extends StatelessWidget {
  const _SectionMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
      child: Text(text, style: AppTextStyles.itemSubtitle),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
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
                              report.catName ?? 'Unlisted cat',
                              style: AppTextStyles.itemTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${report.summary} · ${report.place} · '
                        '${timeAgo(report.createdAt)}',
                        style: AppTextStyles.itemSubtitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                CatPhoto(
                  photo: report.photoUrl,
                  size: AppSpacing.smallThumbnail,
                ),
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({required this.station, required this.onTap});

  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Show whichever of food and water has waited longer.
    final isFood = station.lastFoodAt == null ||
        (station.lastWaterAt != null &&
            station.foodHours >= station.waterHours);
    final neverRefilled =
        isFood ? station.lastFoodAt == null : station.lastWaterAt == null;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(station.name, style: AppTextStyles.itemTitle),
                      Text(
                        isFood ? 'Food' : 'Water',
                        style: AppTextStyles.itemSubtitle,
                      ),
                    ],
                  ),
                ),
                if (neverRefilled)
                  const Text('No refill yet', style: AppTextStyles.itemSubtitle)
                else
                  HoursText(
                    hours: isFood ? station.foodHours : station.waterHours,
                  ),
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}
