import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/cat_lists.dart';
import '../../models/cat.dart';
import '../../providers/cat_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/cat_photo.dart';
import '../../widgets/primary_button.dart';

class AddEditCatScreen extends StatefulWidget {
  const AddEditCatScreen({super.key, this.cat});

  final Cat? cat;

  @override
  State<AddEditCatScreen> createState() => _AddEditCatScreenState();
}

class _AddEditCatScreenState extends State<AddEditCatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _photoController = TextEditingController();

  String? _zone;
  String? _colour;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final cat = widget.cat;
    if (cat != null) {
      _nameController.text = cat.name;
      _descriptionController.text = cat.description;
      _photoController.text = cat.photoUrl;
      _zone = catZones.contains(cat.zone) ? cat.zone : null;
      _colour = catCoats.contains(cat.coat) ? cat.coat : null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _photoController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final oldCat = widget.cat;
    final cat = Cat(
      id: oldCat?.id ?? '',
      name: _nameController.text.trim(),
      zone: _zone!,
      coat: _colour ?? '',
      description: _descriptionController.text.trim(),
      tags: oldCat?.tags ?? [],
      photoUrl: _photoController.text.trim(),
      lastSeenAt: oldCat?.lastSeenAt,
      lastSeenPlace: oldCat?.lastSeenPlace,
      mapPosition: oldCat?.mapPosition,
    );

    final provider = context.read<CatProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      if (oldCat == null) {
        await provider.addCat(cat);
      } else {
        await provider.updateCat(cat);
        // The open profile still holds the old object.
        oldCat
          ..name = cat.name
          ..zone = cat.zone
          ..coat = cat.coat
          ..description = cat.description
          ..photoUrl = cat.photoUrl;
      }
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('${cat.name} saved')));
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the cat. Try again.')),
      );
    }
  }

  Future<void> _remove(Cat cat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Remove ${cat.name} from the directory?',
          style: AppTextStyles.itemTitle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final provider = context.read<CatProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      await provider.deleteCat(cat);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('${cat.name} removed')));
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Could not remove ${cat.name}. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.cat;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (cat != null)
            TextButton(
              onPressed: _isSaving ? null : () => _remove(cat),
              child: const Text(
                'Remove from directory',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
        ],
        actionsPadding: const EdgeInsets.only(right: AppSpacing.small),
      ),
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
                      const Text('ADMIN', style: AppTextStyles.label),
                      const SizedBox(height: AppSpacing.tiny),
                      Text(
                        cat == null ? 'Add cat' : 'Edit cat',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      // Photo
                      if (_photoController.text.trim().startsWith('http')) ...[
                        AspectRatio(
                          aspectRatio: 2,
                          child: CatPhoto(
                            photo: _photoController.text.trim(),
                            size: AppSpacing.photoTile,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                      ],
                      AppTextField(
                        label: 'Photo URL',
                        controller: _photoController,
                        keyboardType: TextInputType.url,
                        helperText: 'Optional',
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final url = (value ?? '').trim();
                          if (url.isEmpty || url.startsWith('http')) {
                            return null;
                          }
                          return 'Enter a link that starts with http.';
                        },
                      ),
                      const SizedBox(height: AppSpacing.large),
                      // Fields
                      AppTextField(
                        label: 'Name',
                        controller: _nameController,
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Enter a name.'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Dropdown(
                              label: 'ZONE',
                              value: _zone,
                              options: catZones,
                              onChanged: (value) => _zone = value,
                              validator: (value) =>
                                  value == null ? 'Choose a zone.' : null,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.pagePadding),
                          Expanded(
                            child: _Dropdown(
                              label: 'COLOUR',
                              value: _colour,
                              options: catCoats,
                              onChanged: (value) => _colour = value,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.large),
                      AppTextField(
                        label: 'Description',
                        controller: _descriptionController,
                        maxLines: 4,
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
                  label: 'Save',
                  onPressed: _save,
                  isLoading: _isSaving,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.small),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          style: AppTextStyles.body,
          hint: const Text('Choose', style: AppTextStyles.itemSubtitle),
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Text(option, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}
