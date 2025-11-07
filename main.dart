import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// State
import 'state/calories_provider.dart';

// Screens (adjust imports if your paths differ)
import 'onboarding_screen.dart';
import 'sign_in_screen.dart';
import 'create_account_screen.dart';
import 'forgot_password_screen.dart';
import 'otp_verification_screen.dart';
import 'main_screen.dart';

// Optional: calories pages if you want to navigate to them via routes
// import 'calories_page.dart';
// import 'custom_add_page.dart';
// import 'calorie_scanner.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MPApp());
}

class MPApp extends StatelessWidget {
  const MPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CaloriesProvider()..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'mp',
        theme: _buildTheme(),
        // Start with onboarding; navigate to SignIn/CreateAccount/Main as needed
        home: const OnboardingScreen(),

        // Centralize your routes here to make navigation easy
        routes: {
          '/onboarding': (_) => const OnboardingScreen(),
          '/signin': (_) => const SignInScreen(),
          '/create-account': (_) => const CreateAccountScreen(),
          '/forgot-password': (_) => const ForgotPasswordScreen(),
          '/otp': (_) => const OtpVerificationScreen(),
          '/main': (_) => const MainScreen(),
          // '/calories': (_) => const CaloriesPage(),
          // '/add-food': (_) => const CustomAddPage(),
          // '/scan-food': (_) => const CalorieScanner(),
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    // Dark theme tuned to the colors used in the calories UI (optional)
    const bg = Color(0xFF140D2F);
    const card = Color(0xFF1D1541);

    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        primary: const Color(0xFF8E7CFF),
        secondary: const Color(0xFFB0A6FF),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: card,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        labelStyle: const TextStyle(color: Colors.white70),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        iconColor: Colors.white70,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 16),
        subtitleTextStyle: const TextStyle(color: Colors.white70, fontSize: 14),
      ),
    );
  }
}
