// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'providers/tracking_provider.dart';
// import 'screens/home_screen.dart';
// // import 'screens/map_screen.dart';
// // import 'screens/sessions_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => TrackingProvider()),
//       ],
//       child: MaterialApp(
//         title: 'Advanced Location Tracker',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           useMaterial3: true,
//         ),
//         darkTheme: ThemeData.dark(),
//         home: HomeScreen(),
//         // routes: {
//         //   '/sessions': (context) => SessionsScreen(),
//         //   '/map': (context) => MapScreen(),
//         // },
//       ),
//     );
//   }
// }







import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:provider/provider.dart';
import 'package:veuzapp/services/database_service.dart';
import 'providers/tracking_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/background_service.dart';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:provider/provider.dart';
import 'providers/tracking_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await DatabaseService().initDatabase();
  // await initializeBackgroundService();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {



  void main() {
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TrackingProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: MyApp(),
      ),
    );
  }

  // class MyApp extends StatelessWidget {
  // @override
  // Widget build(BuildContext context) {
  // return Consumer<ThemeProvider>(
  // builder: (context, themeProvider, child) {
  // return MaterialApp(
  // title: 'Location Tracker',
  // theme: ThemeData.light(),
  // darkTheme: ThemeData.dark(),
  // themeMode: themeProvider.themeMode,
  // home: HomeScreen(),
  // );
  // },
  // );
  // }
  // }


  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TrackingProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          // Start listening to system theme changes
          themeProvider.listenToSystemTheme();

          return MaterialApp(
            title: 'Advanced Location Tracker',
            theme: themeProvider.currentTheme,
            darkTheme: ThemeData.dark(), // Fallback dark theme
            themeMode: themeProvider.themeMode,
            home: HomeScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}