import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/refill.dart';
import '../../models/station.dart';
import '../../providers/auth_provider.dart';
import '../../providers/station_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/hours_text.dart';
import '../../widgets/primary_button.dart';

const List<String> _refillTypes = ['Food', 'Water', 'Both'];

class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen({super.key, required this.station});

  final Station station;

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  String _refillType = 'Food';
  bool _saving = false;
  late final Stream<List<Refill>> _refills;

  @override
  void initState() {
    super.initState();
    _refills = context.read<StationProvider>().watchRefills(widget.station.id);
  }

  String _refillTime(DateTime time) {
    final now = DateTime.now();
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final yesterday = now.subtract(const Duration(days: 1));
    if (DateUtils.isSameDay(time, now)) return 'Today $hour:$minute';
    if (DateUtils.isSameDay(time, yesterday)) return 'Yesterday $hour:$minute';
    return '${time.day}/${time.month} $hour:$minute';
  }

  Station _currentStation() {
    return context.read<StationProvider>().stationById(widget.station.id) ??
        widget.station;
  }

  Future<void> _confirmRefill() async {
    final station = _currentStation();
    final what = _refillType == 'Both'
        ? 'food and water'
        : _refillType.toLowerCase();
    final timers = _refillType == 'Both' ? 'timers' : 'timer';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Log $what refill at ${station.name}?',
          style: AppTextStyles.itemTitle.copyWith(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'The $what $timers will start over, and your name will show '
          'next to this refill.',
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
            child: const Text('Log refill'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    final name = auth.firstName.isEmpty ? 'Someone' : auth.firstName;
    final refill = Refill(
      id: '',
      type: _refillType.toLowerCase(),
      byUid: auth.user!.uid,
      byName: name,
      createdAt: DateTime.now(),
    );
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    try {
      await context.read<StationProvider>().logRefill(station, refill);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Refill logged at ${station.name}')),
        );
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not log the refill. Try again.')),
        );
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    // take the latest version from firestore, fall back to the one we got
    final station =
        context.watch<StationProvider>().stationById(widget.station.id) ??
        widget.station;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                children: [
                  // Header
                  Text(
                    'FEEDING STATION · ${station.area.toUpperCase()}',
                    style: AppTextStyles.label,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(station.name, style: AppTextStyles.heading),
                  const SizedBox(height: AppSpacing.large),
                  // Timers
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Timer(
                          label: 'FOOD',
                          time: station.lastFoodAt,
                          hours: station.foodHours,
                          by: station.foodBy,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.medium),
                      Expanded(
                        child: _Timer(
                          label: 'WATER',
                          time: station.lastWaterAt,
                          hours: station.waterHours,
                          by: station.waterBy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: AppSpacing.medium),
                  // Refill type
                  const Text('LOG A REFILL', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.small),
                  Row(
                    children: [
                      for (final type in _refillTypes)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.large,
                          ),
                          child: GestureDetector(
                            onTap: () => setState(() => _refillType = type),
                            child: Text(
                              type,
                              style: AppTextStyles.itemTitle.copyWith(
                                fontSize: 20,
                                color: type == _refillType
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                decoration: type == _refillType
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.small),
                  const Text(
                    'Once you log it, the timer starts over for everyone.',
                    style: AppTextStyles.itemSubtitle,
                  ),
                  const SizedBox(height: AppSpacing.large),
                  // History
                  const Text('HISTORY', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.small),
                  StreamBuilder<List<Refill>>(
                    stream: _refills,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text(
                          'Could not load the history.',
                          style: AppTextStyles.itemSubtitle,
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(AppSpacing.medium),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final refills = snapshot.data!;
                      if (refills.isEmpty) {
                        return const Text(
                          'No refills logged yet.',
                          style: AppTextStyles.itemSubtitle,
                        );
                      }
                      return Column(
                        children: [
                          for (final refill in refills) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.small,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${refill.typeText} · ${refill.byName}',
                                      style: AppTextStyles.body,
                                    ),
                                  ),
                                  Text(
                                    _refillTime(refill.createdAt),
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
                ],
              ),
            ),
            // Action
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: PrimaryButton(
                label: 'Log refill',
                isLoading: _saving,
                onPressed: _confirmRefill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Timer extends StatelessWidget {
  const _Timer({
    required this.label,
    required this.time,
    required this.hours,
    required this.by,
  });

  final String label;
  final DateTime? time;
  final int hours;
  final String by;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        if (time == null)
          const Text('No refill yet', style: AppTextStyles.body)
        else ...[
          HoursText(hours: hours, fontSize: 48),
          Text(by, style: AppTextStyles.itemSubtitle),
        ],
      ],
    );
  }
}
