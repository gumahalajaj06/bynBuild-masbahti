import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/platform/platform_utils.dart';

class SheetChoice<T> {
  final T value;
  final String label;
  const SheetChoice(this.value, this.label);
}

Future<T?> showAdaptiveChoices<T>(
  BuildContext context, {
  required String title,
  required String cancelLabel,
  required List<SheetChoice<T>> choices,
}) {
  if (PlatformUtils.isIOS) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final c in choices)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(c.value),
              child: Text(c.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(cancelLabel),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(title, style: Theme.of(ctx).textTheme.titleMedium),
          ),
          for (final c in choices)
            ListTile(
              title: Text(c.label),
              onTap: () => Navigator.of(ctx).pop(c.value),
            ),
        ],
      ),
    ),
  );
}

Future<bool> showAdaptiveConfirm(
  BuildContext context, {
  required String message,
  required String okLabel,
  required String cancelLabel,
}) async {
  final r = PlatformUtils.isIOS
      ? await showCupertinoDialog<bool>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(cancelLabel)),
              CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(okLabel)),
            ],
          ),
        )
      : await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(cancelLabel)),
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(okLabel)),
            ],
          ),
        );
  return r ?? false;
}
