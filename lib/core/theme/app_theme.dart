import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final theme = FlexThemeData.light(
      scheme: FlexScheme.blueM3,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 10,
      appBarOpacity: 0.95,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 20,
        useTextTheme: true,
        useM2StyleDividerInM3: true,
        defaultRadius: 12.0,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      swapLegacyOnMaterial3: true,
      fontFamily: GoogleFonts.inter().fontFamily,
    );
    
    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displayLarge),
        displayMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displayMedium),
        displaySmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displaySmall),
        headlineLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineLarge),
        headlineMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineMedium),
        headlineSmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineSmall),
        titleLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleLarge),
        titleMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleMedium),
        titleSmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleSmall),
      ),
    );
  }

  static ThemeData get darkTheme {
    final theme = FlexThemeData.dark(
      scheme: FlexScheme.blueM3,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 15,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 30,
        useTextTheme: true,
        useM2StyleDividerInM3: true,
        defaultRadius: 12.0,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      swapLegacyOnMaterial3: true,
      fontFamily: GoogleFonts.inter().fontFamily,
    );

    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displayLarge),
        displayMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displayMedium),
        displaySmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.displaySmall),
        headlineLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineLarge),
        headlineMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineMedium),
        headlineSmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.headlineSmall),
        titleLarge: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleLarge),
        titleMedium: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleMedium),
        titleSmall: GoogleFonts.spaceGrotesk(textStyle: theme.textTheme.titleSmall),
      ),
    );
  }
}
