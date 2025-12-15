import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/connect_wallet_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/bill_details_screen.dart';
import 'screens/bill_payment_screen.dart';
import 'screens/bill_payment_success_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A9B8E)),
        useMaterial3: true,
      ),
      // Named routes - huudasnuudaa burtgeh, huudas hoorondoo damjuulah bolomjtoi
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/connect_wallet': (context) => const ConnectWalletScreen(),
        '/add_expense': (context) => const AddExpenseScreen(),
      },
      onGenerateRoute: (settings) {
        // Arguments-тэй route-ууд
        if (settings.name == '/bill_details') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => BillDetailsScreen(
              serviceName: args['serviceName'],
              date: args['date'],
              amount: args['amount'],
              iconColor: args['iconColor'],
              iconText: args['iconText'],
              billTimestamp: args['billTimestamp'], // Pass timestamp if exists
            ),
          );
        }
        if (settings.name == '/bill_payment') {
          return MaterialPageRoute(
            builder: (context) => const BillPaymentScreen(),
            settings: settings,
          );
        }
        if (settings.name == '/bill_payment_success') {
          return MaterialPageRoute(
            builder: (context) => const BillPaymentSuccessScreen(),
            settings: settings,
          );
        }
        return null;
      },
      initialRoute: '/',
    );
  }
}
