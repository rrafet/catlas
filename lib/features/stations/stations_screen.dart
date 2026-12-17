import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/station.dart';
import '../../providers/station_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/hours_text.dart';
import 'station_detail_screen.dart';

class StationsScreen extends StatelessWidget {
  const StationsScreen({super.key});

  static const double _timerWidth = 64;

  // never refilled stations go first, then the longest wait
  int _waitingHours(Station station) {
    if (station.lastFoodAt == null || station.lastWaterAt == null) {
      return 1 << 30;
    }
    return max(station.foodHours, station.waterHours);
  }

  void _openStation(BuildContext context, Station station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StationDetailScreen(station: station),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stationProvider = context.watch<StationProvider>();
    final stations = [...stationProvider.stations]
      ..sort((a, b) => _waitingHours(b).compareTo(_waitingHours(a)));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            // Header
            const Text('Stations', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.medium),
            const Text(
              "How long it's been since someone logged a refill. After 16 "
              "hours the number turns yellow. It doesn't mean the bowl is "
              "empty, so take a quick look if you're walking by.",
              style: AppTextStyles.itemSubtitle,
            ),
            const SizedBox(height: AppSpacing.large),
            if (stationProvider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.large),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (stationProvider.error != null)
              _Message(text: stationProvider.error!)
            else if (stations.isEmpty)
              const _Message(text: 'No stations yet.')
            else ...[
              // Column titles
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${stations.length} STATIONS',
                      style: AppTextStyles.label,
                    ),
                  ),
                  const SizedBox(
                    width: _timerWidth,
                    child: Text('Food', style: AppTextStyles.itemSubtitle),
                  ),
                  const SizedBox(
                    width: _timerWidth,
                    child: Text('Water', style: AppTextStyles.itemSubtitle),
                  ),
                ],
              ),
              const Divider(),
              // List
              for (final station in stations) ...[
                InkWell(
                  onTap: () => _openStation(context, station),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.small,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                station.name,
                                style: AppTextStyles.itemTitle,
                              ),
                              Text(
                                station.area,
                                style: AppTextStyles.itemSubtitle,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: _timerWidth,
                          child: station.lastFoodAt == null
                              ? const _NoRefill()
                              : HoursText(hours: station.foodHours),
                        ),
                        SizedBox(
                          width: _timerWidth,
                          child: station.lastWaterAt == null
                              ? const _NoRefill()
                              : HoursText(hours: station.waterHours),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(color: AppColors.divider),
              ],
            ],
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

class _NoRefill extends StatelessWidget {
  const _NoRefill();

  @override
  Widget build(BuildContext context) {
    return const Text('No refill yet', style: AppTextStyles.itemSubtitle);
  }
}
