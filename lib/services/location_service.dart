import 'package:location/location.dart' as LocationData;
import 'package:location_platform_interface/location_platform_interface.dart' as LocationData;
import '../models/location_model.dart';

class LocationService {
  final LocationData.Location _location = LocationData.Location();
  bool _serviceEnabled = false;
  LocationData.PermissionStatus? _permissionGranted;

  Future<bool> initializeLocationService() async {
    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _location.requestService();
      if (!_serviceEnabled) {
        return false;
      }
    }

    _permissionGranted = await _location.hasPermission();
    if (_permissionGranted == LocationData.PermissionStatus.denied) {
      _permissionGranted = await _location.requestPermission();
      if (_permissionGranted != LocationData.PermissionStatus.granted) {
        return false;
      }
    }

    return true;
  }

  Stream<LocationData.LocationData> getLocationStream() {
    return _location.onLocationChanged;
  }

  Future<LocationData.LocationData?> getCurrentLocation() async {
    try {
      final locationData = await _location.getLocation();
      return locationData;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  Future<void> configureBackgroundMode() async {
    await _location.enableBackgroundMode(enable: true);
  }
}