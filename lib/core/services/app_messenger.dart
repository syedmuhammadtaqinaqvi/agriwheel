import 'package:flutter/material.dart';

import '../widgets/app_bottom_sheet.dart';

/// User feedback via bottom sheets (same design as sell / pickers).
abstract final class AppMessenger {
  static Future<void> info(BuildContext context, String message, {String? title}) {
    return showAppMessageSheet(
      context,
      message: message,
      title: title,
      kind: AppSheetMessageKind.info,
    );
  }

  static Future<void> error(BuildContext context, String message, {String? title}) {
    return showAppMessageSheet(
      context,
      message: message,
      title: title,
      kind: AppSheetMessageKind.error,
    );
  }

  static Future<void> success(
    BuildContext context,
    String message, {
    String? title,
    VoidCallback? onDismiss,
  }) {
    return showAppMessageSheet(
      context,
      message: message,
      title: title,
      kind: AppSheetMessageKind.success,
      onDismiss: onDismiss,
    );
  }
}