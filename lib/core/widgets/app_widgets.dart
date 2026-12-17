import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Round white back button used on every screen except the dashboards' Home.
class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.chevron_left_rounded, color: AppColors.text, size: 28, semanticLabel: 'Back'),
        ),
      ),
    );
  }
}

/// Back button + page title in one row.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.onBack, this.trailing});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BackCircleButton(onPressed: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
        ),
        ?trailing,
      ],
    );
  }
}

/// White rounded card with a thin border.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.bordered = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool bordered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: bordered ? const BorderSide(color: AppColors.border) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Small uppercase label used at the top of info cards.
class CardLabel extends StatelessWidget {
  const CardLabel(this.text, {super.key, this.color = AppColors.primary});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.6, color: color),
    );
  }
}

/// Section title like "Mother's Wellness".
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
        ?trailing,
      ],
    );
  }
}

/// Rounded progress bar.
class RoundedProgress extends StatelessWidget {
  const RoundedProgress({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.background = AppColors.track,
    this.height = 10,
  });

  final double value;
  final Color color;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        color: color,
        backgroundColor: background,
      ),
    );
  }
}

/// Checklist row with strike-through when done.
class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.text, required this.checked, required this.onChanged});

  final String text;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: checked,
      onChanged: (v) => onChanged(v ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      dense: true,
      visualDensity: VisualDensity.compact,
      title: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          color: checked ? AppColors.textSubtle : AppColors.text,
          decoration: checked ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}

/// Pill segmented control (e.g. Pregnancy | My Child).
class PillSegment extends StatelessWidget {
  const PillSegment({super.key, required this.labels, required this.selected, required this.onChanged});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.track, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final on = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: on
                      ? const [BoxShadow(color: Color(0x262A2230), blurRadius: 3, offset: Offset(0, 1))]
                      : null,
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: on ? AppColors.text : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Selectable chip (purple when selected).
class ChoiceChipButton extends StatelessWidget {
  const ChoiceChipButton({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.primary : AppColors.inputBorder, width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// Colored square with an initial letter (used for list items).
class LetterBadge extends StatelessWidget {
  const LetterBadge({super.key, required this.letter, required this.index, this.size = 40});

  final String letter;
  final int index;
  final double size;

  static const _palette = [
    [AppColors.lavender, AppColors.primaryDark],
    [AppColors.yellowBg, AppColors.yellowText],
    [AppColors.greenBg, AppColors.green],
    [AppColors.blueBg, AppColors.blue],
  ];

  @override
  Widget build(BuildContext context) {
    final c = _palette[index % _palette.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c[0], borderRadius: BorderRadius.circular(12)),
      child: Text(letter, style: TextStyle(fontSize: size * 0.42, fontWeight: FontWeight.w900, color: c[1])),
    );
  }
}

/// List tile used for guide topics, recipes, etc.
class TopicTile extends StatelessWidget {
  const TopicTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.index,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final int index;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          LetterBadge(letter: title.characters.first, index: index),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

/// Bulleted list.
class BulletList extends StatelessWidget {
  const BulletList(this.items, {super.key, this.fontSize = 15});

  final List<String> items;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: TextStyle(fontSize: fontSize, height: 1.5)),
                Expanded(child: Text(t, style: TextStyle(fontSize: fontSize, height: 1.5))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Numbered steps with purple number circles.
class NumberedSteps extends StatelessWidget {
  const NumberedSteps(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Text('${i + 1}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(steps[i], style: const TextStyle(fontSize: 15, height: 1.5)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Dashed placeholder used where an illustration will go.
class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({super.key, required this.label, this.height = 150, this.color});

  final String label;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: color ?? AppColors.lavender,
        borderRadius: BorderRadius.circular(20),
        border: color == null ? Border.all(color: const Color(0xFFC9B7E3), width: 1.5) : null,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: color == null ? AppColors.primaryDark : Colors.white,
        ),
      ),
    );
  }
}

/// Grey medical disclaimer text.
class DisclaimerText extends StatelessWidget {
  const DisclaimerText({
    super.key,
    this.text =
        'Educational information only. This app does not replace professional medical advice, prenatal care, or pediatric consultations.',
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.textMuted));
  }
}

/// Labeled text field with optional "(optional)" hint.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.optional = false,
    this.validator,
    this.keyboardType,
    this.obscure = false,
    this.suffix,
    this.readOnly = false,
    this.onTap,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.required = false,
    this.errorText,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;

  /// Shown in red under the field (for checks done outside a Form).
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final bool optional;

  /// Shows a red * after the label.
  final bool required;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final Widget? suffix;
  final bool readOnly;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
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
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscure,
          readOnly: readOnly,
          onTap: onTap,
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          decoration: InputDecoration(hintText: hint, suffixIcon: suffix, errorText: errorText),
        ),
      ],
    );
  }
}

/// Red asterisk shown after the label of a required field.
const requiredMark = TextSpan(
  text: ' *',
  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900),
);

/// "* Required" note shown at the top of forms.
class RequiredNote extends StatelessWidget {
  const RequiredNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '*', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900)),
          TextSpan(text: ' Required field'),
        ],
      ),
      style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w700),
    );
  }
}

/// Date field that opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
    this.required = false,
    this.errorText,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool optional;

  /// Shows a red * after the label.
  final bool required;

  /// Shown in red under the field (e.g. when a required date is missing).
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    final text = value == null ? 'Select a date' : '${value!.month}/${value!.day}/${value!.year}';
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
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            final now = DateTime.now();
            final first = firstDate ?? DateTime(now.year - 7);
            final last = lastDate ?? DateTime(now.year + 1);
            var initial = value ?? now;
            if (initial.isBefore(first)) initial = first;
            if (initial.isAfter(last)) initial = last;
            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: first,
              lastDate: last,
            );
            if (picked != null) onChanged(picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(
              suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
              errorText: errorText,
            ),
            child: Text(
              text,
              style: TextStyle(fontSize: 16, color: value == null ? AppColors.textSubtle : AppColors.text),
            ),
          ),
        ),
      ],
    );
  }
}