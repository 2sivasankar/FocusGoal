import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:focus_goal/core/extensions/context_extensions.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double widthFactor;
  final Color? color;
  final bool isLink;
  final IconData? icon;
  final String? routeName;
  final bool usePush;
  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.widthFactor = 0.75,
    this.color,
    this.isLink = false,
    this.icon,
    this.routeName,
    this.usePush = false,
  });

  @override
  Widget build(BuildContext context) {
    void handlePress() {
      if (routeName != null) {
        usePush ? context.push(routeName!) : context.go(routeName!);
        Navigator.pushNamed(context, routeName!);
      } else {
        if (onPressed != null) {
          onPressed!();
        }
      }
    }

    if (isLink) {
      return GestureDetector(
        onTap: handlePress,
        child: Text(
          text,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.primary,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      );
    }

    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * widthFactor,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: icon != null
              ? Icon(icon, color: context.colors.onPrimary)
              : const SizedBox.shrink(),
          label: Text(
            text,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),

          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.primary,
            foregroundColor: context.colors.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
