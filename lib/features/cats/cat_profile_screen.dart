import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../models/sighting.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/primary_button.dart';
import '../reports/report_cat_screen.dart';
import '../sightings/new_sighting_screen.dart';
import 'add_edit_cat_screen.dart';

class CatProfileScreen extends StatefulWidget {
  const CatProfileScreen({super.key, required this.cat});

  final Cat cat;

  @override
  State<CatProfileScreen> createState() => _CatProfileScreenState();
}

class _CatProfileScreenState extends State<CatProfileScreen> {
  late final Stream<List<Sighting>> _sightings;

  @override
  void initState() {
    super.initState();
    _sightings = context.read<CatProvider>().watchSightings(widget.cat.id);
  }

  // take the latest version from the provider so new sightings show up here
  Cat _latest(List<Cat> cats) {
    for (final cat in cats) {
      if (cat.id == widget.cat.id) return cat;
    }
    return widget.cat;
  }

  void _logSighting() {
    final cat = _latest(context.read<CatProvider>().cats);
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => NewSightingScreen(initialCat: cat),
      ),
    );
  }

  void _edit() {
    final cat = _latest(context.read<CatProvider>().cats);
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => AddEditCatScreen(cat: cat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = _latest(context.watch<CatProvider>().cats);
    final photoSize =
        MediaQuery.sizeOf(context).width - AppSpacing.pagePadding * 2;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (context.watch<AuthProvider>().isAdmin)
            TextButton(onPressed: _edit, child: const Text('Edit')),
        ],
        actionsPadding: const EdgeInsets.only(right: AppSpacing.small),
      ),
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
                    CatPhoto(photo: cat.photoUrl, size: photoSize),
                    const SizedBox(height: AppSpacing.large),
                    Text(cat.name, style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.tiny),
                    Text(cat.zone, style: AppTextStyles.itemSubtitle),
                    if (cat.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.medium),
                      Text(cat.description, style: AppTextStyles.body),
                    ],
                    const SizedBox(height: AppSpacing.medium),
                    Text(
                      cat.lastSeenAt == null
                          ? 'Not seen yet.'
                          : 'Last seen ${timeAgo(cat.lastSeenAt!)} near ${cat.lastSeenPlace}.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.large),
                    // Sightings
                    const Text('RECENT SIGHTINGS', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.small),
                    StreamBuilder<List<Sighting>>(
                      stream: _sightings,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text(
                            'Could not load the sightings.',
                            style: AppTextStyles.itemSubtitle,
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(AppSpacing.medium),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final sightings = snapshot.data!;
                        if (sightings.isEmpty) {
                          return const Text(
                            'No sightings logged yet.',
                            style: AppTextStyles.itemSubtitle,
                          );
                        }
                        return Column(
                          children: [
                            for (final sighting in sightings) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.small,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        sighting.place,
                                        style: AppTextStyles.body,
                                      ),
                                    ),
                                    Text(
                                      timeAgo(sighting.seenAt),
                                      style: AppTextStyles.itemSubtitle,
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(color: AppColors.divider),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                ),
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'I saw this cat',
                      onPressed: _logSighting,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (context) => ReportCatScreen(initialCat: cat),
                      ),
                    ),
                    child: const Text(
                      'Report a problem',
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
