import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/cat_lists.dart';
import '../../models/cat.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
import '../../services/settings_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/cat_card.dart';
import 'add_edit_cat_screen.dart';
import 'cat_profile_screen.dart';

String _normalize(String text) {
  const replacements = {
    'ç': 'c',
    'Ç': 'c',
    'ğ': 'g',
    'Ğ': 'g',
    'ı': 'i',
    'İ': 'i',
    'ö': 'o',
    'Ö': 'o',
    'ş': 's',
    'Ş': 's',
    'ü': 'u',
    'Ü': 'u',
  };
  var result = text;
  replacements.forEach((from, to) => result = result.replaceAll(from, to));
  return result.toLowerCase();
}

class CatsScreen extends StatefulWidget {
  const CatsScreen({super.key});

  @override
  State<CatsScreen> createState() => _CatsScreenState();
}

class _CatsScreenState extends State<CatsScreen> {
  final _settings = SettingsService();
  String _query = '';
  String _selectedZone = 'All';

  @override
  void initState() {
    super.initState();
    _loadZone();
  }

  Future<void> _loadZone() async {
    final zone = await _settings.loadZone();
    if (!mounted || zone == null || !catZones.contains(zone)) return;
    setState(() => _selectedZone = zone);
  }

  void _selectZone(String zone) {
    setState(() => _selectedZone = zone);
    _settings.saveZone(zone);
  }

  List<Cat> _visibleCats(List<Cat> cats) {
    final query = _normalize(_query);
    return cats
        .where((cat) => _selectedZone == 'All' || cat.zone == _selectedZone)
        .where((cat) => _normalize(cat.name).contains(query))
        .toList();
  }

  Future<void> _removeCat(Cat cat) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<CatProvider>().deleteCat(cat);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${cat.name} removed')));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not remove ${cat.name}. Try again.')),
        );
    }
  }

  void _openProfile(Cat cat) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CatProfileScreen(cat: cat)),
    );
  }

  void _addCat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const AddEditCatScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catProvider = context.watch<CatProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final visibleCats = _visibleCats(catProvider.cats);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            // Header
            Row(
              children: [
                const Expanded(child: Text('Cats', style: AppTextStyles.title)),
                if (isAdmin)
                  TextButton(
                    onPressed: _addCat,
                    child: const Text('+ Add cat'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            // Search
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search by name',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            // Zones
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: AppSpacing.medium,
                children: [
                  for (final zone in ['All', ...catZones])
                    _ZoneTab(
                      label: zone,
                      selected: zone == _selectedZone,
                      onTap: () => _selectZone(zone),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            // List
            if (catProvider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.large),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (catProvider.error != null)
              _Message(text: catProvider.error!)
            else if (catProvider.cats.isEmpty)
              const _Message(text: 'No cats yet.')
            else if (visibleCats.isEmpty)
              const _Message(text: 'No cats found')
            else ...[
              Text(
                visibleCats.length == 1
                    ? '1 cat'
                    : '${visibleCats.length} cats',
                style: AppTextStyles.itemSubtitle,
              ),
              const SizedBox(height: AppSpacing.small),
            ],
            for (final cat in visibleCats)
              Dismissible(
                key: ValueKey(cat.id),
                direction: isAdmin
                    ? DismissDirection.endToStart
                    : DismissDirection.none,
                background: const _RemoveBackground(),
                onDismissed: (_) => _removeCat(cat),
                child: CatCard(cat: cat, onTap: () => _openProfile(cat)),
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

class _ZoneTab extends StatelessWidget {
  const _ZoneTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: AppSpacing.tiny),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: selected
              ? AppTextStyles.itemSubtitle.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                )
              : AppTextStyles.itemSubtitle,
        ),
      ),
    );
  }
}

class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.textPrimary,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.delete_outline, color: AppColors.onPrimary),
          const SizedBox(height: AppSpacing.tiny),
          Text(
            'Remove',
            style: AppTextStyles.body.copyWith(color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}
