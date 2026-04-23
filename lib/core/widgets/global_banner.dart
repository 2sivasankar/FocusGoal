// global_banner.dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';

enum BannerType { success, error, info }

class GlobalBanner {
  static void show(
    BuildContext context, {
    required String message,
    Color? backgroundColor,
    BannerType type = BannerType.error,

    int durationSeconds = 15,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = context.colors;
    late final Color bgColor;
    late final Color textColor;
    late final IconData icon;

    switch (type) {
      case BannerType.success:
        bgColor = colorScheme.primaryContainer;
        textColor = colorScheme.onPrimaryContainer;
        icon = Icons.check_circle_outline;
        break;
      case BannerType.info:
        bgColor = colorScheme.tertiaryContainer;
        textColor = colorScheme.onTertiaryContainer;
        icon = Icons.info_outline;
        break;
      default:
        bgColor = colorScheme.errorContainer;
        textColor = colorScheme.onErrorContainer;
        icon = Icons.error_outline;
        break;
    }
    messenger.hideCurrentSnackBar(); // hide any old message
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        dismissDirection: DismissDirection.horizontal,
        backgroundColor: bgColor,
        duration: Duration(seconds: durationSeconds),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: context.text.bodyMedium?.copyWith(color: textColor),
              ),
            ),
            GestureDetector(
              onTap: () => messenger.hideCurrentSnackBar(),
              child: Icon(Icons.close, color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
