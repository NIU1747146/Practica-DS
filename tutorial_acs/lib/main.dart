import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tutorial_acs/screen_partition.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/strings.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // when the language changes in the menu the app is rebuilt with the new locale
    return ValueListenableBuilder<String>(
      valueListenable: language,
      builder: (context, lang, child) => MaterialApp(
        locale: Locale(lang),
        supportedLocales: const [Locale('en'), Locale('es'), Locale('ca')],
        // translates the texts of flutter itself, like the tooltip of the back button
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        // removes the debug banner that hides the home button
        title: 'ACS',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue, // instead of deepPurple
            brightness: Brightness.light,),
          useMaterial3: true,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 20), // size of hello
          ),
          // see https://docs.flutter.dev/cookbook/design/themes
        ),
        home: const ScreenPartition(id: "ROOT"),
      ),
    );
  }
}
