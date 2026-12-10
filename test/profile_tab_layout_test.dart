import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agriwheel/core/theme/app_theme.dart';
import 'package:agriwheel/modules/auth/domain/auth_session.dart';
import 'package:agriwheel/modules/profile/presentation/screens/more_screen.dart';

void main() {
  testWidgets('More tab shows product links and guest profile header', (tester) async {
    AuthSession.instance.logout();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const ColoredBox(
          color: Colors.white,
          child: SizedBox.expand(child: MoreScreen()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Rent a truck'), findsOneWidget);
    expect(find.text('Sell my truck / machinery'), findsOneWidget);
    expect(find.text('My ads'), findsOneWidget);
  });
}