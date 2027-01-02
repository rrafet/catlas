import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cat.dart';
import '../../models/report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cat_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/settings_service.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/choice_row.dart';
import '../../widgets/primary_button.dart';
import '../map/pick_location_screen.dart';

class ReportCatScreen extends StatefulWidget {
  const ReportCatScreen({super.key, this.initialCat});

  final Cat? initialCat;

  @override
  State<ReportCatScreen> createState() => _ReportCatScreenState();
}

class _ReportCatScreenState extends State<ReportCatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _settings = SettingsService();

  Cat? _cat;
  String? _location;
  bool _submitted = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _cat = widget.initialCat;
    _loadDraft();
  }

  // Brings back the text the user typed last time but did not send.
  Future<void> _loadDraft() async {
    final draft = await _settings.loadReportDraft();
    if (!mounted || draft == null || _descriptionController.text.isNotEmpty) {
      return;
    }
    _descriptionController.text = draft;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _chooseCat() async {
    // The real cats from Firestore, already loaded by CatProvider.
    final cats = context.read<CatProvider>().cats;
    final cat = await showModalBottomSheet<Cat>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            if (cats.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.pagePadding),
                child: Text(
                  'No cats to choose from yet.',
                  style: AppTextStyles.itemSubtitle,
                ),
              ),
            for (final cat in cats)
              ListTile(
                leading: CatPhoto(photo: cat.photoUrl, size: 40),
                title: Text(cat.name, style: AppTextStyles.itemTitle),
                subtitle: Text(cat.zone, style: AppTextStyles.itemSubtitle),
                onTap: () => Navigator.pop(context, cat),
              ),
          ],
        ),
      ),
    );
    if (cat != null) {
      setState(() => _cat = cat);
    }
  }

  Future<void> _chooseLocation() async {
    final location = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const PickLocationScreen()),
    );
    if (location != null) {
      setState(() => _location = location);
    }
  }

  // A short title for the report list: the first sentence of the
  // description, cut to 40 characters.
  String _summaryFrom(String description) {
    final firstSentence = description.split(RegExp(r'[.!?\n]')).first.trim();
    if (firstSentence.length <= 40) return firstSentence;
    return '${firstSentence.substring(0, 40).trim()}…';
  }

  Future<void> _send() async {
    if (_isSending) return;
    setState(() => _submitted = true);
    final descriptionValid = _formKey.currentState!.validate();
    if (!descriptionValid || _location == null) return;

    final description = _descriptionController.text.trim();
    final report = Report(
      id: '',
      catId: _cat?.id,
      catName: _cat?.name,
      summary: _summaryFrom(description),
      description: description,
      place: _location!,
      // No photo upload yet, so a linked cat's photo is used instead.
      photoUrl: _cat?.photoUrl ?? '',
      status: 'open',
      authorUid: context.read<AuthProvider>().user!.uid,
      createdAt: DateTime.now(),
      resolvedAt: null,
      resolvedBy: null,
    );

    setState(() => _isSending = true);
    try {
      await context.read<ReportProvider>().addReport(report);
      _settings.clearReportDraft();
      if (!mounted) return;
      _showSentDialog();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not send the report. Try again.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showSentDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report sent.', style: AppTextStyles.heading),
        content: const Text(
          'It now appears in Needs Help.',
          style: AppTextStyles.itemSubtitle,
        ),
        actions: [
          PrimaryButton(
            label: 'Done',
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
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
                      const Text('Report a cat', style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.large),
                      // Photo
                      if (_cat != null) ...[
                        AspectRatio(
                          aspectRatio: 2,
                          child: CatPhoto(
                            photo: _cat!.photoUrl,
                            size: AppSpacing.photoTile,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.large),
                      ],
                      // Cat
                      ChoiceRow(
                        label: 'CAT  (optional)',
                        value: _cat?.name,
                        emptyText: 'Not linked to a cat',
                        onPressed: _chooseCat,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      // Location
                      ChoiceRow(
                        label: 'LOCATION',
                        value: _location,
                        emptyText: 'Not set',
                        errorText: _submitted && _location == null
                            ? 'Add where you saw the cat.'
                            : null,
                        onPressed: _chooseLocation,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      // Description
                      AppTextField(
                        label: "What's wrong?",
                        controller: _descriptionController,
                        maxLines: 4,
                        onChanged: _settings.saveReportDraft,
                        validator: (value) => (value ?? '').trim().length < 10
                            ? 'Tell us a little about what you saw.'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.large),
                    ],
                  ),
                ),
              ),
              // Action
              Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: PrimaryButton(
                  label: _isSending ? 'Sending…' : 'Send report',
                  onPressed: _send,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
