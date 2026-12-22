import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gbfjwnfxabwpnhbavtrg.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdiZmp3bmZ4YWJ3cG5oYmF2dHJnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTUxMDczMzQsImV4cCI6MjExMDY4MzMzNH0.uNUeCE_RJh_kAXO_1oi2FFwSLcY4LD8wFvPWsFRpYFk',
  );

  runApp(const BoutiqueApp());
}

class BoutiqueApp extends StatelessWidget {
  const BoutiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color inkBlack = Color(0xFF111111);
    const Color pureWhite = Color(0xFFFFFFFF);
    const Color pageBg = Color(0xFFF8F9FA);
    const Color hairlineBorder = Color(0xFFE4E4E7);

    final ThemeData baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: pageBg,
      typography: Typography.material2021(),
      colorScheme: const ColorScheme.light(
        primary: inkBlack,
        onPrimary: pureWhite,
        secondary: Color(0xFF27272A),
        onSecondary: pureWhite,
        surface: pureWhite,
        onSurface: inkBlack,
        surfaceContainerHighest: pageBg,
        outline: hairlineBorder,
      ),
    );

    return ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: MaterialApp(
        title: 'Atelier Noir',
        debugShowCheckedModeBanner: false,
        theme: baseTheme.copyWith(
          appBarTheme: const AppBarTheme(
            backgroundColor: pureWhite,
            foregroundColor: inkBlack,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: inkBlack,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
            shape: Border(
              bottom: BorderSide(color: hairlineBorder, width: 1),
            ),
          ),
          cardTheme: CardThemeData(
            color: pureWhite,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: hairlineBorder),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: inkBlack,
              foregroundColor: pureWhite,
              elevation: 0,
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: inkBlack,
              foregroundColor: pureWhite,
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
