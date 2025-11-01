import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mytravaly/search_results.dart';
import 'firebase_options.dart';

import 'package:mytravaly/home_screen.dart';
import 'package:mytravaly/login_screen.dart';
import 'package:mytravaly/signup_screen.dart';
import 'package:mytravaly/wrapper_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTravaly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),

      initialRoute: '/',
      routes: {
        '/': (_) => const WrapperScreen(),
        '/home': (_) => const HomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/search': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          return SearchResultsScreen(query: args?.toString() ?? '');
        },
      },
    );
  }
}
