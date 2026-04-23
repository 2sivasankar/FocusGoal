//lib/presentation/widgets/add_item_dialog.dart
//some doubt with logic.i will clear later
import 'package:flutter/material.dart';
import 'package:focus_goal/core/extensions/context_extensions.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../../core/utils/error_handler.dart';

Future<Map<String, String>?> showAddItemDialog({
  required BuildContext context,
  required String title,
  required List<String> fields,
  required Future<void> Function(Map<String, String>) onSubmit,

  // NEW OPTIONAL PARAMETERS:
  Map<String, String>? initialValues,
  String actionText = "Create",
}) async {
  final controllers = {
    for (var f in fields)
      f: TextEditingController(text: initialValues?[f] ?? ""),
  };

  bool isLoading = false;

  return showDialog<Map<String, String>>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: context.colors.surface,
            title: Text(
              title,
              style: context.text.titleLarge?.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: fields.map((field) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: CustomTextField(
                      controller: controllers[field]!,
                      label: field,
                      widthFactor: 1,
                    ),
                  );
                }).toList(),
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(ctx),
                child: Text(
                  "Cancel",
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
              isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : PrimaryButton(
                      text: actionText,
                      widthFactor: 0.45,
                      onPressed: () async {
                        final data = {
                          for (var f in fields) f: controllers[f]!.text.trim(),
                        };

                        final empty = data.entries.firstWhere(
                          (e) => e.value.isEmpty,
                          orElse: () => const MapEntry('', ''),
                        );

                        if (empty.key.isNotEmpty) {
                          ErrorHandler.handle(
                            ctx,
                            '${empty.key} cannot be empty',
                          );
                          return;
                        }

                        setState(() => isLoading = true);
                        try {
                          await onSubmit(data);
                          if (ctx.mounted) Navigator.pop(ctx, data);
                        } catch (e) {
                          ErrorHandler.handle(ctx, e);
                        } finally {
                          if (ctx.mounted) setState(() => isLoading = false);
                        }
                      },
                    ),
            ],
          );
        },
      );
    },
  );
}
