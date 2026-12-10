import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// Identidade visual do UFSCar Planner.
//
// As cores são as do site oficial da UFSCar (ufscar.br), confirmadas em
// 2026-12-09: azul-petróleo profundo, azul, laranja e vermelho de detalhe.
// Não há manual oficial de identidade publicado, e a logo oficial da
// universidade não tem uma versão com uso claramente permitido para este
// aplicativo independente. Por isso o app usa uma marca tipográfica limpa
// ("UFSCar Planner", veja UFSCarWordmark) nessas cores, e não copia o
// arquivo oficial da logo. A homologação da identidade visual com a UFSCar
// segue como item do roadmap.

// Cores oficiais da UFSCar.
const ufscarDeep = Color(0xFF004666);
const ufscarDeepDark = Color(0xFF003349);
const ufscarBlue = Color(0xFF007BB3);
const ufscarSky = Color(0xFF64BEE8);
const ufscarSkyLight = Color(0xFFA7DAF2);
const ufscarSkyPale = Color(0xFFDBECFE);
const ufscarOrange = Color(0xFFFF6C29);
const ufscarOrangeSoft = Color(0xFFFFEDE3);
const ufscarRed = Color(0xFFC4183C);
const ufscarGreen = Color(0xFF2E7653);
const ufscarGreenSoft = Color(0xFFEAF3EE);

// Gradiente principal do app: azul-petróleo para azul UFSCar.
const ufscarGradient = LinearGradient(
  colors: [ufscarDeep, ufscarBlue],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Nomes usados pelo restante do aplicativo, agora com os valores da UFSCar.
const navy = ufscarDeep;
const navyDeep = ufscarDeepDark;
const orange = ufscarOrange;
const cream = Color(0xFFEFF6FB);
const surface = Colors.white;
const ink = Color(0xFF1D2B38);
const muted = Color(0xFF5F7283);
const line = Color(0xFFDCE8F0);

class AppTheme {
  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ufscarDeep,
        brightness: Brightness.light,
        primary: ufscarDeep,
        secondary: ufscarOrange,
        tertiary: ufscarBlue,
        surface: surface,
        error: ufscarRed,
      ),
      scaffoldBackgroundColor: cream,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 72,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: ufscarDeepDark, fontSize: 32, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(color: ufscarDeepDark, fontSize: 27, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: ink, fontSize: 15, height: 1.5),
        bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.45),
        bodySmall: TextStyle(color: muted, fontSize: 12, height: 1.4),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: ufscarDeep, width: 1.5)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: ufscarSkyPale,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: ufscarSkyPale,
      ),
      chipTheme: const ChipThemeData(
        selectedColor: ufscarSkyPale,
        backgroundColor: surface,
        side: BorderSide(color: line),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ufscarDeep;
          return null;
        }),
      ),
    );
  }
}
