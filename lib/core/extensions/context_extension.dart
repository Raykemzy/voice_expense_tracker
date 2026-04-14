import 'package:flutter/material.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';

extension BuildContextX on BuildContext {
  /// Returns the current ThemeData.
  ThemeData get theme => Theme.of(this);

  /// Returns the current TextTheme.
  TextTheme get textTheme => theme.textTheme;

  /// Returns the current ColorScheme.
  ColorScheme get colorScheme => theme.colorScheme;

  /// Returns MediaQueryData.
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Pushes a new route.
  Future<T?> push<T>(Widget page) {
    return Navigator.of(this).push<T>(
      MaterialPageRoute(builder: (context) => page),
    );
  }

  /// Pushes a new route and removes all previous routes.
  Future<T?> pushAndRemoveUntil<T>(Widget page) {
    return Navigator.of(this).pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (context) => page),
      (route) => false,
    );
  }

  /// Pops the current route.
  void pop<T>([T? result]) {
    Navigator.of(this).pop(result);
  }

  // ── Snackbars ──

  void showSuccess(String message, {String? actionLabel, VoidCallback? onAction}) {
    _showSnackBar(
      message,
      AppColors.success,
      Icons.check_circle_outline_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void showError(String message) {
    _showSnackBar(message, AppColors.error, Icons.error_outline_rounded);
  }

  void showInfo(String message) {
    _showSnackBar(message, AppColors.accent, Icons.info_outline_rounded);
  }

  void _showSnackBar(
    String message,
    Color color,
    IconData icon, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          padding: EdgeInsets.zero,
          content: Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(this).hideCurrentSnackBar();
                      onAction();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        side: const BorderSide(color: Colors.white30),
                      ),
                    ),
                    child: Text(
                      actionLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
  }
}
