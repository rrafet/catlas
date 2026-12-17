import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../models/station.dart';
import '../../providers/cat_provider.dart';
import '../../providers/station_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/campus_map.dart';
import '../../widgets/cat_photo.dart';
import '../cats/cat_profile_screen.dart';
import '../stations/station_detail_screen.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  void _openProfile(BuildContext context, String catId) {
    Cat? latest;
    for (final cat in context.read<CatProvider>().cats) {
      if (cat.id == catId) latest = cat;
    }
    if (latest == null) return;
    final cat = latest;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CatProfileScreen(cat: cat)),
    );
  }

  void _showCat(BuildContext context, Cat cat) {
    final place = cat.lastSeenPlace ?? '';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat.name, style: AppTextStyles.heading),
                  const SizedBox(height: AppSpacing.tiny),
                  Text(
                    place.isEmpty ? cat.seenText : '$place · ${cat.seenText}',
                    style: AppTextStyles.itemSubtitle,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            CatPhoto(photo: cat.photoUrl, size: AppSpacing.thumbnail),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openProfile(context, cat.id);
            },
            child: const Text('View profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(
    BuildContext context,
    List<Station> stations,
    List<Cat> seenCats,
  ) {
    return CampusMap(
      markers: [
        for (final station in stations)
          MapMarker(
            position: station.mapPosition,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StationDetailScreen(station: station),
                ),
              ),
              child: const CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.accent,
                child: Icon(
                  Icons.restaurant,
                  size: 16,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        for (final cat in seenCats)
          MapMarker(
            position: cat.mapPosition!,
            child: GestureDetector(
              onTap: () => _showCat(context, cat),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.textPrimary,
                child: ClipOval(child: CatPhoto(photo: cat.photoUrl, size: 32)),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final catProvider = context.watch<CatProvider>();
    final stationProvider = context.watch<StationProvider>();
    final error = catProvider.error ?? stationProvider.error;
    final seenCats = catProvider.cats
        .where((cat) => cat.mapPosition != null)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.all(AppSpacing.pagePadding),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Map', style: AppTextStyles.title),
              ),
            ),
            // Map
            if (catProvider.isLoading || stationProvider.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (error != null)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    child: Text(
                      error,
                      style: AppTextStyles.itemSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            else ...[
              if (seenCats.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    0,
                    AppSpacing.pagePadding,
                    AppSpacing.medium,
                  ),
                  child: Text(
                    'No sightings yet. Log one to see cats here.',
                    style: AppTextStyles.itemSubtitle,
                    textAlign: TextAlign.center,
                  ),
                ),
              Expanded(
                child: _buildMap(context, stationProvider.stations, seenCats),
              ),
            ],
            // Footer
            const Padding(
              padding: EdgeInsets.all(AppSpacing.medium),
              child: Text(
                'Markers show reported sightings, not live tracking.',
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
