import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screen/splash_screen.dart';
import 'screen/onboarding_screen.dart';
import 'screen/auth_screens.dart';
import 'screen/home_page.dart';
import 'screen/product_screens.dart';
import 'screen/cart_screens.dart';
import 'screen/other_screens.dart';
import 'theme/app_theme.dart';
import 'services/data_migration.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // One-time data migration: upload dummy products to Firestore
 //await DataMigration.uploadProductsToFirestore();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MaisonCoutureApp());
}

class MaisonCoutureApp extends StatelessWidget {
  const MaisonCoutureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maison Couture House',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.gold,
          brightness: Brightness.light,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
        ),
        fontFamily: 'Montserrat',
      ),
      home: const AuthGate(),
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const HomePage(),
        '/category': (context) => const CategoryPage(),
        '/productListing': (context) => const ProductListingPage(),
        '/productDetails': (context) => const ProductDetailsPage(),
        '/search': (context) => SearchPage(),
        '/cart': (context) => const CartPage(),
        '/checkout': (context) => const CheckoutPage(),
        '/payment': (context) => const PaymentPage(),
        '/wishlist': (context) => const WishlistPage(),
        '/profile': (context) => ProfilePage(),
        '/orders': (context) => OrdersPage(),
        '/orderTracking': (context) => OrderTrackingPage(),
        '/settings': (context) => SettingsPage(),
        '/notifications': (context) => NotificationsPage(),
      },
    );
  }
}

/// Checks Firebase auth state and routes accordingly:
/// - Logged in  → HomePage
/// - Logged out → SplashScreen (which leads to onboarding → login)
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // While checking auth state, show splash
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // User is logged in
        if (snapshot.hasData) {
          return const HomePage();
        }

        // User is not logged in
        return const SplashScreen();
      },
    );
  }
}
