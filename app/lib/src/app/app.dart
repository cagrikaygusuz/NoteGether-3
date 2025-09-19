import 'package:flutter/material.dart';

import 'package:app/src/core/config/router/app_router.dart';
import 'package:app/src/core/config/theme/app_theme.dart';

class NoteGetherApp extends StatelessWidget {
  const NoteGetherApp({super.key});

  static final AppRouter _router = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'NoteGether',
      theme: buildLightTheme(),
      routerConfig: _router.router,
    );
  }
}
