import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracking_provider.dart';


class TrackingButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TrackingProvider>(
      builder: (context, trackingProvider, child) {
        return FloatingActionButton.extended(
          onPressed: () {
            if (trackingProvider.isTracking) {
              trackingProvider.stopTracking();
            } else {
              trackingProvider.startTracking();
            }
          },
          icon: AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: trackingProvider.isTracking
                ? Icon(Icons.stop, key: Key('stop'))
                : Icon(Icons.play_arrow, key: Key('play')),
          ),
          label: AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: trackingProvider.isTracking
                ? Text('Stop Tracking', key: Key('stop-text'))
                : Text('Start Tracking', key: Key('start-text')),
          ),
          backgroundColor: trackingProvider.isTracking ? Colors.red : Colors.green,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        );
      },
    );
  }
}