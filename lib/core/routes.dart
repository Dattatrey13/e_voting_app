import 'package:flutter/material.dart';
import '../views/splash_screen.dart';
import '../views/home_screen.dart';
import '../views/results_screen.dart';
import '../views/thank_you_screen.dart';
import '../views/create_party_screen.dart';

class Routes {
  static const String splash = '/';
  static const String home = '/home';
  static const String results = '/results';
  static const String thankYou = '/thank-you';
  static const String createParty = '/create-party';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case results:
        return MaterialPageRoute(builder: (_) => const ResultsScreen());
      case thankYou:
        return MaterialPageRoute(builder: (_) => const ThankYouScreen());
      case createParty:
        return MaterialPageRoute(builder: (_) => const CreatePartyScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}