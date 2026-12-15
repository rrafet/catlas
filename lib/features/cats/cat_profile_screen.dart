import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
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
  // take the latest version from the provider so new sightings show up here
  Cat get _cat {
    final cats = context.watch<CatProvider>().cats;
    for (final cat in cats) {
      if (cat.id == widget.cat.id) return cat;
    }
    return widget.cat;
  }

  Future<void> _logSighting() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => NewSightingScreen(initialCat: widget.cat),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => AddEditCatScreen(cat: widget.cat),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cat = _cat;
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
