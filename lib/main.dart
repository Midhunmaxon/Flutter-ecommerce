import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'routes/app_router.dart';
import 'services/firebase_product_service.dart';
import 'core/theme_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue anyway - Firebase might not be critical for initial UI
  }

  // Seed products in background (non-blocking)
  try {
    ProductService().seedSampleProducts();
  } catch (e) {
    print('Error seeding products: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wholesale Hub',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppTheme.bgDark,
        primaryColor: AppTheme.primaryTeal,
        colorScheme: ColorScheme.light(
          primary: AppTheme.primaryTeal,
          secondary: AppTheme.accentGold,
          surface: AppTheme.bgSurface,
          onPrimary: Colors.white,
          onSecondary: AppTheme.deepNavy,
          onSurface: AppTheme.textPrimary,
          background: AppTheme.bgDark,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppTheme.bgSurface,
          foregroundColor: AppTheme.textPrimary,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.08),
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: AppTheme.primaryTeal, size: 24),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppTheme.textPrimary, fontSize: 16, height: 1.5),
          bodyMedium: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
          bodySmall: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.5),
          titleLarge: TextStyle(color: AppTheme.textPrimary, fontSize: 28, fontWeight: FontWeight.w700, height: 1.3),
          titleMedium: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
          titleSmall: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600, height: 1.3),
          labelLarge: TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppTheme.bgSurface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: AppTheme.radiusMedium,
            borderSide: const BorderSide(color: AppTheme.bgBorder, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppTheme.radiusMedium,
            borderSide: const BorderSide(color: AppTheme.bgBorder, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppTheme.radiusMedium,
            borderSide: const BorderSide(color: AppTheme.primaryTeal, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: AppTheme.radiusMedium,
            borderSide: const BorderSide(color: AppTheme.errorRed, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: AppTheme.radiusMedium,
            borderSide: const BorderSide(color: AppTheme.errorRed, width: 2),
          ),
          prefixIconColor: AppTheme.primaryTeal,
          suffixIconColor: AppTheme.primaryTeal,
          hintStyle: const TextStyle(color: AppTheme.textHint, fontSize: 14),
          labelStyle: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.w600, fontSize: 14),
          errorStyle: const TextStyle(color: AppTheme.errorRed, fontSize: 12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryTeal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppTheme.radiusMedium,
            ),
            elevation: 4,
            shadowColor: AppTheme.primaryTeal.withOpacity(0.28),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryTeal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryTeal,
            side: const BorderSide(color: AppTheme.primaryTeal, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: AppTheme.radiusMedium,
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppTheme.accentGold,
          foregroundColor: AppTheme.bgDark,
          elevation: 6,
          highlightElevation: 10,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppTheme.bgSurface,
          disabledColor: AppTheme.bgBorder,
          selectedColor: AppTheme.primaryTeal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          labelStyle: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 13),
          secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
          brightness: Brightness.light,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppTheme.primaryTeal,
          linearMinHeight: 6,
          circularTrackColor: AppTheme.bgBorder,
        ),
        dividerTheme: const DividerThemeData(
          color: AppTheme.bgBorder,
          thickness: 1,
          space: 16,
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const AppRouter(),
    );
  }
}
 