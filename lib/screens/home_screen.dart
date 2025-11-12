import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:veuzapp/screens/session_screen.dart';
import '../providers/theme_provider.dart';
import '../providers/tracking_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final isDarkMode = ThemeData().brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Location Tracker'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SessionsScreen())
            ),
          ),
        ],
      ),
      body: Consumer<TrackingProvider>(
        builder: (context, trackingProvider, child) {
          final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 5,),
                GestureDetector(
                onTap: (){
                final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                themeProvider.toggleTheme();
                },
                child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Text("Theme Change:${!themeProvider.isDarkMode ? "Dark":"Light"}"),
                IconButton(
                icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                themeProvider.toggleTheme();
                },
                ),
                ],
                ),
                ),
                Spacer(),
                _buildStatusCard(context, trackingProvider),
                const SizedBox(height: 20),
                _buildTrackingInfo(trackingProvider),
                const SizedBox(height: 20),
                _buildActionButtons(trackingProvider),
                const SizedBox(height: 20),
                _buildSyncButton(trackingProvider),
                Spacer(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, TrackingProvider provider) {
    // TrackingProvider.checkConnectivity();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: provider.isTracking
                ? Colors.green.withOpacity(0.3)
                : Colors.grey.withOpacity(0.3),
            blurRadius: provider.isTracking ? 20 : 8,
            spreadRadius: provider.isTracking ? 2 : 1,
          ),
        ],
      ),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: Icon(
                  provider.isTracking ? Icons.gps_fixed : Icons.gps_not_fixed,
                  key: ValueKey<bool>(provider.isTracking),
                  size: 64,
                  color: provider.isTracking ? Colors.green : Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  color: provider.isTracking ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
                child: Text(
                  provider.isTracking ? 'TRACKING ACTIVE' : 'TRACKING INACTIVE',
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: provider.isOnline ? Colors.blue.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: provider.isOnline ? Colors.blue : Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      provider.isOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                        color: provider.isOnline ? Colors.blue : Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackingInfo(TrackingProvider provider) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: provider.isTracking
          ? ScaleTransition(
        scale: _pulseAnimation,
        child: Container(
          key: const ValueKey('tracking-info'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade50, Colors.blue.shade100],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Current Session',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoItem('Points', '${provider.currentLocations.length}'),
                  _buildInfoItem('Duration', _calculateDuration(provider)),
                ],
              ),
            ],
          ),
        ),
      )
          : const SizedBox(key: ValueKey('empty-tracking')),
    );
  }

  Widget _buildInfoItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  String _calculateDuration(TrackingProvider provider) {
    if (provider.currentSession == null) return '0s';

    final duration = DateTime.now().difference(provider.currentSession!.startTime);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  Widget _buildActionButtons(TrackingProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildAnimatedButton(
          isActive: !provider.isTracking,
          icon: Icons.play_arrow,
          label: 'Start',
          color: Colors.green,
          onPressed: provider.isTracking ? null : () => provider.startTracking(),
        ),
        _buildAnimatedButton(
          isActive: provider.isTracking,
          icon: Icons.stop,
          label: 'Stop',
          color: Colors.red,
          onPressed: provider.isTracking ? () => provider.stopTracking() : null,
        ),
      ],
    );
  }

  Widget _buildAnimatedButton({
    required bool isActive,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 300),
      scale: isActive ? 1.0 : 0.9,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
            colors: [color, Color.lerp(color, Colors.black, 0.1)!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isActive ? null : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: ElevatedButton.icon(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              icon,
              key: ValueKey<bool>(isActive),
              color: isActive ? Colors.white : Colors.grey,
            ),
          ),
          label: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: isActive ? Colors.white : Colors.grey,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  Widget _buildSyncButton(TrackingProvider provider) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: OutlinedButton.icon(
        icon: AnimatedRotation(
          duration: const Duration(milliseconds: 1000),
          turns: provider.isOnline ? _pulseAnimation.value * 0.1 : 0,
          child: const Icon(Icons.sync),
        ),
        label: const Text('Sync Data'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.blue,
          side: BorderSide(
            color: provider.isOnline ? Colors.blue : Colors.orange,
            width: 2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: () => provider.manualSync(),
      ),
    );
  }
}