import 'package:flutter/material.dart';

class ChatsFilterScope extends InheritedWidget {
  const ChatsFilterScope({
    super.key,
    required this.unreadOnly,
    required this.onUnreadOnlyChanged,
    required super.child,
  });

  final bool unreadOnly;
  final ValueChanged<bool> onUnreadOnlyChanged;

  static ChatsFilterScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ChatsFilterScope>();
  }

  @override
  bool updateShouldNotify(ChatsFilterScope oldWidget) => unreadOnly != oldWidget.unreadOnly;
}