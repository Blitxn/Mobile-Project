import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    this.controller,
    this.hint = 'Search destinations, temples, islands...',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onClear,
    this.suffix,
    this.autofocus = false,
    this.prefixIcon = Icons.search,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final Widget? suffix;
  final bool autofocus;
  final IconData prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.lg),
            child: Icon(prefixIcon, color: AppColors.primary, size: 21),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              textInputAction: TextInputAction.search,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.lg,
                ),
              ),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onTap: onTap,
            ),
          ),
          if (onClear != null && controller != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller!,
              builder:
                  (BuildContext context, TextEditingValue value, Widget? child) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.primary,
                  tooltip: 'Clear search',
                  visualDensity: VisualDensity.compact,
                );
              },
            )
          else if (suffix != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: suffix,
            ),
        ],
      ),
    );
  }
}
