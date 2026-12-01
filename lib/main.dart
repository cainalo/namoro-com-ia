
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/fides_content.dart';
import 'screens/fides_app.dart';

const bool fidesSupabaseEnabled =
    bool.fromEnvironment('FIDES_SUPABASE_ENABLED', defaultValue: false);
const String fidesSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String fidesSupabaseKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var remoteEnabled = false;
  if (fidesSupabaseEnabled &&
      fidesSupabaseUrl.startsWith('https://') &&
      fidesSupabaseKey.isNotEmpty) {
    try {
      await Supabase.initialize(
        url: fidesSupabaseUrl,
        publishableKey: fidesSupabaseKey,
      );
      remoteEnabled = true;
    } catch (_) {
      // O aplicativo continua utilizável com progresso local caso o serviço
      // remoto esteja indisponível ou ainda não tenha sido configurado.
    }
  }
  final content = await FidesContent.load();
  runApp(FidesEtOratio(content: content, supabaseEnabled: remoteEnabled));
}

class FidesEtOratio extends StatelessWidget {
  const FidesEtOratio({
    super.key,
    required this.content,
    required this.supabaseEnabled,
  });

  final FidesContent content;
  final bool supabaseEnabled;

  static const forest = Color(0xFF294536);
  static const forestDeep = Color(0xFF1D3428);
  static const leaf = Color(0xFF617A5C);
  static const gold = Color(0xFFB18D50);
  static const clay = Color(0xFFA85C45);
  static const ink = Color(0xFF2D332D);
  static const muted = Color(0xFF73766C);
  static const paper = Color(0xFFF4EFE4);
  static const surface = Color(0xFFFFFDF7);
  static const line = Color(0xFFE3DACB);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
      primary: forest,
      secondary: gold,
      surface: surface,
      error: clay,
    );
    return MaterialApp(
      title: 'Fides et Oratio',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: paper,
        fontFamily: 'sans-serif',
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          foregroundColor: forestDeep,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: forestDeep,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            fontFamily: 'serif',
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
              color: forestDeep,
              fontFamily: 'serif',
              fontSize: 34,
              height: 1.12,
              fontWeight: FontWeight.w600),
          headlineMedium: TextStyle(
              color: forestDeep,
              fontFamily: 'serif',
              fontSize: 27,
              height: 1.16,
              fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(
              color: forestDeep,
              fontFamily: 'serif',
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w600),
          titleLarge: TextStyle(
              color: forestDeep,
              fontFamily: 'serif',
              fontSize: 20,
              fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: ink, fontSize: 16, height: 1.65),
          bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.55),
          bodySmall: TextStyle(color: muted, fontSize: 12, height: 1.45),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: line),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: forest, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: leaf.withValues(alpha: .16),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? forest : muted,
            );
          }),
        ),
      ),
      home: FidesAuthGate(
        content: content,
        supabaseEnabled: supabaseEnabled,
      ),
    );
  }
}
