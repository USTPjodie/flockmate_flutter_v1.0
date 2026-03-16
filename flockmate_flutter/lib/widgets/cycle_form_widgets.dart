import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Scaffold ────────────────────────────────────────────────────────────────

/// Shared green-header scaffold for all cycle action forms
class CycleFormScaffold extends StatelessWidget {
  final String title;
  final String cycleName;
  final Color accentColor;
  final Widget child;

  const CycleFormScaffold({
    super.key,
    required this.title,
    required this.cycleName,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Green header
          Container(
            color: AppTheme.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 16, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppTheme.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.white,
                            ),
                          ),
                          Text(
                            cycleName,
                            style: TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontSize: 12,
                              color: AppTheme.white.withValues(alpha: 0.8),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.assignment_outlined,
                          color: AppTheme.white, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Scrollable body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Form Card ────────────────────────────────────────────────────────────────

class CycleFormCard extends StatelessWidget {
  final String sectionTitle;
  final List<Widget> children;

  const CycleFormCard({
    super.key,
    required this.sectionTitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sectionTitle,
              style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

// ── Form Field ───────────────────────────────────────────────────────────────

class CycleFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const CycleFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final fillColor = isDark ? AppTheme.darkInput : AppTheme.lightGray;
    final labelColor = isDark ? AppTheme.darkSubtext : AppTheme.darkGray;
    final inputTextColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontName,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            onChanged: onChanged,
            style: TextStyle(
              fontFamily: AppTheme.fontName,
              fontSize: 14,
              color: inputTextColor,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 13,
                color: AppTheme.gray,
              ),
              filled: true,
              fillColor: fillColor,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppTheme.primary, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppTheme.error, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppTheme.error, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Date Field ────────────────────────────────────────────────────────────────

class CycleDateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const CycleDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final fillColor = isDark ? AppTheme.darkInput : AppTheme.lightGray;
    final labelColor = isDark ? AppTheme.darkSubtext : AppTheme.darkGray;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontName,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 16, color: AppTheme.primary),
                  const SizedBox(width: 10),
                  Text(
                    '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}/'
                    '${date.year}',
                    style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontSize: 14,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Submit Button ─────────────────────────────────────────────────────────────

class CycleSubmitButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool loading;
  final VoidCallback onTap;

  const CycleSubmitButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: AppTheme.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: loading ? null : onTap,
          icon: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppTheme.white),
                )
              : Icon(icon, size: 18),
          label: Text(
            loading ? 'Saving...' : label,
            style: const TextStyle(
              fontFamily: AppTheme.fontName,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Info Banner ───────────────────────────────────────────────────────────────

class CycleInfoBanner extends StatelessWidget {
  final Color color;
  final String title;
  final String message;

  const CycleInfoBanner({
    super.key,
    required this.color,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(
              fontFamily: AppTheme.fontName,
              fontSize: 13,
              color: color,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Two-column row ────────────────────────────────────────────────────────────

class CycleTwoColumnRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const CycleTwoColumnRow({super.key, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}

// ── Switch Row ────────────────────────────────────────────────────────────────

class CycleSwitchRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const CycleSwitchRow({
    super.key,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    )),
                Text(subtitle,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontSize: 12,
                      color: AppTheme.gray,
                    )),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────────

class CycleSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const CycleSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightGray;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: borderColor, width: 1))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 14,
                color: AppTheme.gray,
              )),
          Text(value,
              style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              )),
        ],
      ),
    );
  }
}

// ── Checklist Item ────────────────────────────────────────────────────────────

class CycleChecklistItem extends StatelessWidget {
  final String title;
  final String description;
  final bool value;
  final VoidCallback onTap;

  const CycleChecklistItem({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightGray;
    final uncheckedBg = isDark ? AppTheme.darkInput : AppTheme.lightGray;
    final uncheckedBorder = isDark ? AppTheme.darkBorder : AppTheme.gray;
    final titleColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: borderColor, width: 1)),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: value ? AppTheme.primary : uncheckedBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: value ? AppTheme.primary : uncheckedBorder,
                    width: 1.5,
                  ),
                ),
                child: value
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.white, size: 16)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontFamily: AppTheme.fontName,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: value ? AppTheme.primary : titleColor,
                      )),
                  const SizedBox(height: 2),
                  Text(description,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontName,
                        fontSize: 12,
                        color: AppTheme.gray,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
