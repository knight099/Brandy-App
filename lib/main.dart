import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/routing/app_router.dart';
import 'core/theme/brandy_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the status bar to dark icons on light background
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  // Pre-load Google Fonts
  GoogleFonts.config.allowRuntimeFetching = true;

  runApp(
    const ProviderScope(
      child: BrandyApp(),
    ),
  );
}

class BrandyApp extends ConsumerWidget {
  const BrandyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BrandPulse AI',
      debugShowCheckedModeBanner: false,
      theme: BrandyTheme.light,
      routerConfig: router,
    );
  }
}
