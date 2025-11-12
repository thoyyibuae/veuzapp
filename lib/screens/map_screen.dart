import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../models/location_model.dart';
import '../providers/tracking_provider.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;








  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Map'),
      ),
      body: Consumer<TrackingProvider>(
        builder: (context, trackingProvider, child) {
          final locations = trackingProvider.currentLocations;

          if (locations.isEmpty) {
            return const Center(
              child: Text('No location data available'),
            );
          }

          final LatLngBounds bounds = _calculateBounds(locations);

          return GoogleMap(
            onMapCreated: (controller) {
              _mapController = controller;
              _animateToBounds(bounds);
            },
            initialCameraPosition: CameraPosition(
              target: LatLng(
                locations.first.latitude,
                locations.first.longitude,
              ),
              zoom: 14,
            ),
            polylines: {
              Polyline(
                polylineId: const PolylineId('route'),
                points: locations.map((location) =>
                    LatLng(location.latitude, location.longitude)
                ).toList(),
                color: Colors.blue,
                width: 4,
              ),
            },
            markers: {
              Marker(
                markerId: const MarkerId('start'),
                position: LatLng(
                  locations.first.latitude,
                  locations.first.longitude,
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
              ),
              if (locations.length > 1)
                Marker(
                  markerId: const MarkerId('end'),
                  position: LatLng(
                    locations.last.latitude,
                    locations.last.longitude,
                  ),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                ),
            },
          );
        },
      ),
    );
  }

  LatLngBounds _calculateBounds(List<LocationData> locations) {
    double? minLat, maxLat, minLng, maxLng;

    for (final location in locations) {
      minLat = minLat == null ? location.latitude : (minLat < location.latitude ? minLat : location.latitude);
      maxLat = maxLat == null ? location.latitude : (maxLat > location.latitude ? maxLat : location.latitude);
      minLng = minLng == null ? location.longitude : (minLng < location.longitude ? minLng : location.longitude);
      maxLng = maxLng == null ? location.longitude : (maxLng > location.longitude ? maxLng : location.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat!, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );
  }

  void _animateToBounds(LatLngBounds bounds) {
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 50),
      );
    }
  }
}