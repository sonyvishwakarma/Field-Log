import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/shop_visit.dart';
import 'ui_tokens.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key});

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final form = GlobalKey<FormState>();
  final shop = TextEditingController();
  final note = TextEditingController();
  final imagePicker = ImagePicker();
  XFile? shopPhoto;
  VisitOutcome outcome = VisitOutcome.sale;
  bool saving = false;

  @override
  void dispose() {
    shop.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: saving ? null : () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Log Visit',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Text(
              'NEW VISIT',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Capture Shop Visit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.55,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your visit is saved on this device first and can sync later.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shop details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: shop,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      hintText: 'e.g. Green Valley Market',
                      helperText: 'Required',
                      labelStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF758196),
                      ),
                      helperStyle: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF66758A),
                      ),
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a shop name to continue'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Visit outcome',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final item in VisitOutcome.values)
                        Builder(
                          builder: (context) {
                            final selected = outcome == item;
                            final color = UiTokens.outcomeColor(item);
                            return ChoiceChip(
                              label: Text(item.label),
                              selected: selected,
                              selectedColor: color,
                              backgroundColor: color.withValues(alpha: 0.10),
                              side: BorderSide(
                                color: selected
                                    ? color
                                    : color.withValues(alpha: 0.30),
                              ),
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : color,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.05,
                              ),
                              showCheckmark: true,
                              checkmarkColor: Colors.white,
                              onSelected: saving
                                  ? null
                                  : (_) => setState(() => outcome = item),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shop front photo(optional)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Optional · add a photo for this visit',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (shopPhoto case final photo?) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(photo.path),
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: saving ? null : _capturePhoto,
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Retake'),
                        ),
                        TextButton.icon(
                          onPressed: saving
                              ? null
                              : () => setState(() => shopPhoto = null),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                        ),
                      ],
                    ),
                  ] else
                    OutlinedButton.icon(
                      onPressed: saving ? null : _capturePhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const Text('Take shop photo'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visit note',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: note,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 3,
                    maxLines: 5,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'Add a follow-up detail or reminder',
                      alignLabelWithHint: true,
                      labelStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF758196),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton.icon(
            onPressed: saving ? null : _save,
            icon: saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(saving ? 'Saving visit…' : 'Save visit'),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    Navigator.pop(context, (
      shop.text.trim(),
      outcome,
      note.text.trim(),
      shopPhoto?.path,
    ));
  }

  Future<void> _capturePhoto() async {
    try {
      final photo = await imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (photo != null && mounted) setState(() => shopPhoto = photo);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not capture shop photo: $error')),
      );
    }
  }
}
