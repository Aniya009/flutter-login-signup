import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:login_signup/screens/auth_screen.dart';
import 'package:login_signup/screens/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final String? supabaseUrl = dotenv.env['SUPABASE_URL']?.trim();
  final String? supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY']?.trim();
  if (supabaseUrl == null ||
      supabaseAnonKey == null ||
      supabaseUrl.isEmpty ||
      supabaseAnonKey.isEmpty ||
      supabaseUrl.contains('your_supabase')) {
    throw Exception(
      'Invalid .env: set SUPABASE_URL and SUPABASE_ANON_KEY from Supabase Dashboard → Settings → API Keys, then restart the app (not hot reload).',
    );
  }
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color accentPurple = Color(0xFF7C5CBF);
    const Color scaffoldDark = Color(0xFF0D0D0D);

    final bool hasSession =
        Supabase.instance.client.auth.currentSession != null;

    return MaterialApp(
      title: 'My First Flutter App',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: scaffoldDark,
        primaryColor: accentPurple,
        colorScheme: ColorScheme.dark(
          primary: accentPurple,
          surface: scaffoldDark,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: 'Inter',
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentPurple,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      initialRoute: hasSession ? '/home' : '/auth',
      routes: {
        '/auth': (BuildContext context) => const AuthScreen(),
        '/home': (BuildContext context) => const HomeScreen(),
      },
    );
  }
}
