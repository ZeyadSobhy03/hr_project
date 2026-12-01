import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:hr_project/core/resources/routes/route_manger.dart';
import 'package:hr_project/core/theme/theme_manger.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: RouteManger.router,
      initialRoute: RouteManger.loginScreen,
      theme: ThemeManger.theme,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [
        Locale('ar', 'EG'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,   // from material_ui
        GlobalWidgetsLocalizations.delegate,    // from flutter_localizations
        GlobalCupertinoLocalizations.delegate,  // from cupertino_ui
      ],
    );
  }
}