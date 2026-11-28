import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fisica_ar/core/theme/app_theme.dart';
import 'package:fisica_ar/features/splash/splash_screen.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = true;
  runApp(const ProviderScope(child: FisicaArApp()));
}

class FisicaArApp extends StatelessWidget {
  const FisicaArApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VectorLab AR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const SplashScreen(),
    );
  }
}
