import 'package:flutter/foundation.dart';

/// Bump after posting a listing so [HomeScreen] reloads recent items.
final class HomeRefreshBus {
  HomeRefreshBus._();
  static final HomeRefreshBus instance = HomeRefreshBus._();

  final ValueNotifier<int> tick = ValueNotifier(0);

  void bump() => tick.value++;
}