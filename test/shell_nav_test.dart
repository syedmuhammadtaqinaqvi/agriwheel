import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agriwheel/core/theme/app_theme.dart';
import 'package:agriwheel/modules/shell/presentation/screens/main_shell_screen.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Main shell shows Pak-style bottom labels', (tester) async {
    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MainShellScreen(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, __) => const SizedBox())]),
            StatefulShellBranch(routes: [GoRoute(path: '/ads', builder: (_, __) => const SizedBox())]),
            StatefulShellBranch(routes: [GoRoute(path: '/chats', builder: (_, __) => const SizedBox())]),
            StatefulShellBranch(routes: [GoRoute(path: '/more', builder: (_, __) => const SizedBox())]),
          ],
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light(), routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Ads'), findsOneWidget);
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
  });
}