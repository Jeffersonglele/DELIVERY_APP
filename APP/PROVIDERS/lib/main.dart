import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../pages/dashboard.dart';
import '../pages/home.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser le token au démarrage
  await ProviderApiService.initToken();

  // Charger le token depuis le stockage local
  final authService = AuthService();
  await authService.loadToken();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthService()..loadToken(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          appBarTheme: const AppBarTheme(surfaceTintColor: Colors.white),
        ),
        // Définissez les routes
        routes: {
          // Remplacez l'ancienne animation par la nouvelle
          '/': (context) => const ImprovedOnboardingAnimation(),
          '/home': (context) => const HomePage(),
          '/login': (context) => const ImprovedOnboardingAnimation(),
        },
        initialRoute: '/',
      ),
    );
  }
}
