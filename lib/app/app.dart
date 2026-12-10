import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/providers/auth_session_provider.dart';
import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class AgriWheelApp extends StatefulWidget {
  const AgriWheelApp({super.key, required this.authProvider});

  final AuthSessionProvider authProvider;

  @override
  State<AgriWheelApp> createState() => _AgriWheelAppState();
}

class _AgriWheelAppState extends State<AgriWheelApp> {
  late final _router = createAppRouter(widget.authProvider);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthSessionProvider>.value(value: widget.authProvider),
      ],
      child: MaterialApp.router(
        title: 'AgriWheel',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
        builder: (context, child) {
          final system = MediaQuery.textScalerOf(context);
          final factor = (system.scale(14) / 14).clamp(0.85, 1.15) * 0.95;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(factor)),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
