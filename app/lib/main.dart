import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'router/app_router.dart';

void main() {
  runApp(
    // ProviderScope wajib ada di root agar Riverpod bekerja
    const ProviderScope(
      child: KulinerNusaApp(),
    ),
  );
}

class KulinerNusaApp extends StatelessWidget {
  const KulinerNusaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'KulinerNusa',
      debugShowCheckedModeBanner: false,

      // Tema terang & gelap Material 3 — palet hangat kuliner
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: ThemeMode.system,

      // go_router
      routerConfig: appRouter,
    );
  }
}
