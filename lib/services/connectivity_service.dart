import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Debounce duration to avoid spammy checks
  static const Duration _debounceDuration = Duration(seconds: 2);
  Timer? _debounceTimer;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _controller.stream;

  ConnectivityService() {
    // Start listening to native connectivity changes
    _connectivity.onConnectivityChanged.listen((result) async {
      // Debounce so that we don’t call Firestore multiple times in a short window
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceDuration, () async {
        final online = await isOnline();
        _controller.add(online);
      });
    });

    // Initial check
    _initialCheck();
  }

  Future<void> _initialCheck() async {
    final online = await isOnline();
    _controller.add(online);
  }

  Future<bool> isOnline() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }

      // ✅ Ensure this document exists in Firestore
      await _firestore
          .collection('connectivity_test')
          .doc('test')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));

      return true;
    } catch (e) {
      print('Connectivity check failed: $e');
      return false;
    }
  }

  void dispose() {
    _debounceTimer?.cancel();
    _controller.close();
  }
}
