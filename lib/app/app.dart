import 'package:eventpics_folder_uploader/app/app_controller.dart';
import 'package:eventpics_folder_uploader/app/home_screen.dart';
import 'package:eventpics_folder_uploader/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:eventpics_folder_uploader/l10n/app_localizations.dart';

class EventpicsApp extends StatefulWidget {
  const EventpicsApp({super.key, this.controller});

  /// Only the store screenshots pass their own.
  final AppController? controller;

  @override
  State<EventpicsApp> createState() => _EventpicsAppState();
}

class _EventpicsAppState extends State<EventpicsApp> {
  Locale? _locale;

  void _setLocale(Locale? locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _lightTheme,
      home: HomeScreen(controller: widget.controller, onLocaleChanged: _setLocale),
    );
  }

  final _lightTheme = ThemeData(
    cardTheme: const CardThemeData(color: kMyLightCardColor, elevation: 4, margin: EdgeInsets.all(6)),
    useMaterial3: true,
    primaryColor: Colors.black,
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: const TextStyle(color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.black54),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kMyErrorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kMyErrorColor),
      ),
    ),
    //appBarTheme: const AppBarTheme(elevation: 8, backgroundColor: kMyLightCardColor),
    dialogTheme: const DialogThemeData(
      insetPadding: EdgeInsets.all(20),
    ),
    //colorScheme:ColorScheme.fromSeed(seedColor: const Color(0xFFff5757)).copyWith(primary: const Color(0xFFff5757)),
    colorScheme: const ColorScheme.light(
        primary: Colors.black,
        onPrimary: Colors.white,
        // items on primary
        primaryContainer: Colors.black,
        // FABs
        onPrimaryContainer: Colors.white,
        // Items on FABs
        primaryFixed: null,
        primaryFixedDim: null,
        onPrimaryFixed: null,
        onPrimaryFixedVariant: null,
        secondary: Colors.black,
        // chips
        onSecondary: Colors.black87,
        secondaryContainer: null,
        onSecondaryContainer: null,
        secondaryFixed: null,
        secondaryFixedDim: null,
        onSecondaryFixed: null,
        onSecondaryFixedVariant: null,
        tertiary: null,
        onTertiary: null,
        tertiaryContainer: null,
        tertiaryFixed: null,
        tertiaryFixedDim: null,
        onTertiaryFixed: null,
        onTertiaryFixedVariant: null,
        error: kMyErrorColor,
        onError: Colors.white,
        errorContainer: null,
        onErrorContainer: null,
        surface: kMyLightBackgroundColor,
        //Background color
        onSurface: Colors.black87,
        // Text, Items on cards,...
        surfaceDim: null,
        surfaceBright: null,
        surfaceContainerLowest: null,
        surfaceContainer: null,
        surfaceContainerLow: null,
        surfaceContainerHigh: null,
        surfaceContainerHighest: null,
        onSurfaceVariant: null,
        outline: null,
        outlineVariant: null,
        shadow: Colors.black87,
        scrim: null,
        inverseSurface: null,
        onInverseSurface: null,
        inversePrimary: null,
        surfaceTint: Colors.transparent,
        //over Appbar, Cards,...
        background: null,
        onBackground: null,
        surfaceVariant: null));

}
