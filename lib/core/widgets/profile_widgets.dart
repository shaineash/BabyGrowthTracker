import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';
import 'app_widgets.dart';

/// Opens the gallery and returns the chosen photo as a small base64 JPEG
/// (about 20–60 KB), or null if the user cancels.
///
/// The photo is saved inside the user's Firestore document, so it works on
/// the free Firebase plan without Firebase Storage.
Future<String?> pickProfilePhoto() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 320,
    maxHeight: 320,
    imageQuality: 70,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return base64Encode(bytes);
}

final Map<String, Uint8List> _decoded = {};

Uint8List? _bytes(String photo) {
  if (photo.isEmpty) return null;
  try {
    return _decoded.putIfAbsent(photo, () => base64Decode(photo));
  } catch (_) {
    return null;
  }
}

/// Round avatar: the user's photo, or their initial when there is no photo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.photo,
    required this.initial,
    this.radius = 32,
    this.color = AppColors.primary,
  });

  final String photo;
  final String initial;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes(photo);
    if (bytes != null) {
      return CircleAvatar(radius: radius, backgroundImage: MemoryImage(bytes), backgroundColor: AppColors.lavender);
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        initial,
        style: TextStyle(color: Colors.white, fontSize: radius * 0.75, fontWeight: FontWeight.w900),
      ),
    );
  }
}

/// Photo picker used on the setup / edit profile screen: tap to add or change,
/// with a "Remove photo" button when a photo is set.
class PhotoPickerField extends StatelessWidget {
  const PhotoPickerField({super.key, required this.photo, required this.onChanged});

  final String photo;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await pickProfilePhoto();
      if (picked != null) onChanged(picked);
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open the gallery. Please allow photo access.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes(photo);
    return Column(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _pick(context),
          child: Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFB9A6D6), width: 2),
              image: bytes == null ? null : DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover),
            ),
            child: bytes != null
                ? null
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_library_rounded, color: AppColors.primaryDark),
                      SizedBox(height: 2),
                      Text('Add photo',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: () => _pick(context),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: Text(bytes == null ? 'Choose from gallery' : 'Change photo'),
            ),
            if (bytes != null)
              TextButton.icon(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Remove photo?'),
                      content: const Text('Your profile photo will be removed.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: TextButton.styleFrom(foregroundColor: AppColors.error),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) onChanged('');
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Remove photo'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Number-only field with up/down buttons (e.g. pregnancy week 1–40).
/// The number can also be typed.
class NumberStepperField extends StatelessWidget {
  const NumberStepperField({
    super.key,
    required this.label,
    required this.controller,
    this.min = 1,
    this.max = 40,
    this.optional = false,
    this.hint,
    this.onChanged,
    this.required = false,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final int min;
  final int max;
  final bool optional;

  /// Shows a red * after the label.
  final bool required;

  /// Shown in red under the field.
  final String? errorText;
  final String? hint;
  final VoidCallback? onChanged;

  void _step(int delta) {
    final current = int.tryParse(controller.text);
    final next = ((current ?? (delta > 0 ? min - 1 : max + 1)) + delta).clamp(min, max);
    controller.text = '$next';
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, int delta, String tip) => SizedBox(
          width: 44,
          height: 26,
          child: IconButton(
            tooltip: tip,
            padding: EdgeInsets.zero,
            iconSize: 22,
            onPressed: () => _step(delta),
            icon: Icon(icon),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            children: [
              if (required) requiredMark,
              if (optional)
                const TextSpan(
                  text: ' (optional)',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter('$max'.length),
            _RangeFormatter(max),
          ],
          onChanged: (_) => onChanged?.call(),
          decoration: InputDecoration(
            errorText: errorText,
            hintText: hint ?? '$min–$max',
            suffixIcon: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                arrow(Icons.keyboard_arrow_up_rounded, 1, 'Increase'),
                arrow(Icons.keyboard_arrow_down_rounded, -1, 'Decrease'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Blocks typing a number bigger than [max].
class _RangeFormatter extends TextInputFormatter {
  _RangeFormatter(this.max);
  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final n = int.tryParse(newValue.text);
    if (newValue.text.isEmpty || (n != null && n <= max)) return newValue;
    return oldValue;
  }
}