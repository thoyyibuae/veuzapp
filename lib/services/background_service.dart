// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
// import 'location_service.dart';
// import 'database_service.dart';
//
// Future<void> initializeBackgroundService() async {
//   final service = FlutterBackgroundService();
//
//   await service.configure(
//     androidConfiguration: AndroidConfiguration(
//       onStart: onStart,
//       autoStart: true,
//       isForegroundMode: true,
//     ),
//     iosConfiguration: IosConfiguration(
//       autoStart: true,
//       onForeground: onStart,
//       onBackground: onIosBackground,
//     ),
//   );
// }
//
// @pragma('vm:entry-point')
// void onStart() {
//   final service = FlutterBackgroundService();
//   final locationService = LocationService();
//   final dbService = DatabaseService();
//
//   service.on('start_tracking').listen((event) {
//     if (event!['sessionId'] != null) {
//       locationService.startTracking(event['sessionId']);
//     }
//   });
//
//   service.on('stop_tracking').listen((event) {
//     locationService.stopTracking();
//   });
//
//   // Keep service alive
//   service.setForegroundMode(true);
// }
//
// @pragma('vm:entry-point')
// Future<bool> onIosBackground() async {
//   return true;
// }