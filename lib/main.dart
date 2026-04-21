import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/routing/app_router.dart';
import 'core/theme/oddcreator_theme.dart';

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
      child: OddCreatorApp(),
    ),
  );
}

class OddCreatorApp extends ConsumerWidget {
  const OddCreatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'OddCreator AI',
      debugShowCheckedModeBanner: false,
      theme: OddCreatorTheme.light,
      routerConfig: router,
    );
  }
}
