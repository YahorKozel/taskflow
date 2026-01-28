import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  static TextTheme _font(Brightness b) {
    final base = b == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    return GoogleFonts.montserratTextTheme(base);
  }

  static ThemeData light() {
    final font = _font(Brightness.light);
    return FlexThemeData.light(
      colors: const FlexSchemeColor(
        primary: C.accent,
        primaryContainer: Color(0xFFE8E8FF),
        secondary: C.orange,
        secondaryContainer: Color(0xFFFFF3E0),
        tertiary: C.green,
        tertiaryContainer: Color(0xFFE0F7F0),
      ),
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 7,
      subThemesData: _subTheme,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      textTheme: font,
      primaryTextTheme: font,
    );
  }

  static ThemeData dark() {
    final font = _font(Brightness.dark);
    return FlexThemeData.dark(
      colors: const FlexSchemeColor(
        primary: C.accent,
        primaryContainer: C.accentDark,
        secondary: C.orange,
        secondaryContainer: Color(0xFF5C4A1A),
        tertiary: C.green,
        tertiaryContainer: Color(0xFF1A4D3A),
      ),
      scaffoldBackground: C.bgMain,
      surface: C.bgCard,
      dialogBackground: C.bgCard,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 13,
      subThemesData: _subTheme,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      textTheme: font,
      primaryTextTheme: font,
    ).copyWith(
      cardTheme: CardThemeData(
        color: C.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(C.radiusOuter),
          side: const BorderSide(color: C.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: C.bgCard,
        indicatorColor: C.accent.withOpacity(0.2),
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: C.bgCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      scaffoldBackgroundColor: C.bgMain,
      dividerColor: C.border,
    );
  }

  static const _subTheme = FlexSubThemesData(
    blendOnLevel: 20,
    useTextTheme: true,
    useM2StyleDividerInM3: true,
    alignedDropdown: true,
    useInputDecoratorThemeInDialogs: true,
    fabUseShape: true,
    interactionEffects: true,
    bottomNavigationBarElevation: 0,
    inputDecoratorBorderType: FlexInputBorderType.outline,
    inputDecoratorRadius: C.radiusInner,
    inputDecoratorBorderWidth: 1,
    inputDecoratorFocusedBorderWidth: 2,
    cardRadius: C.radiusOuter,
    dialogRadius: C.radiusOuter,
    filledButtonRadius: C.radiusInner,
    outlinedButtonRadius: C.radiusInner,
    textButtonRadius: C.radiusInner,
    fabRadius: 50,
    chipRadius: C.radiusInner,
  );
}
