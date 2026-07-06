import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

enum _ButtonVariant { primary, secondary }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final _ButtonVariant _variant;

  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  }) : _variant = _ButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  }) : _variant = _ButtonVariant.secondary;

  @override
  Widget build(BuildContext context) {
    final isPrimary = _variant == _ButtonVariant.primary;

    return GestureDetector(
      onTap: (loading || onTap == null) ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 54,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          border: isPrimary ? null : Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Center(
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isPrimary ? AppColors.white : AppColors.primary,
                  ),
                )
              : Text(
                  label,
                  style: AppTextStyles.button.copyWith(
                    color: isPrimary ? AppColors.white : AppColors.primary,
                  ),
                ),
        ),
      ),
    );
  }
}
