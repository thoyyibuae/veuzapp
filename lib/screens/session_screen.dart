import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:veuzapp/screens/map_screen.dart';
import '../providers/tracking_provider.dart';

class SessionsScreen extends StatefulWidget {
  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}


class _SessionsScreenState extends State<SessionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Sessions'),
      ),
      body: Consumer<TrackingProvider>(
        builder: (context, trackingProvider, child) {
          final sessions = trackingProvider.sessions;

          if (sessions.isEmpty) {
            return const Center(
              child: Text('No tracking sessions yet'),
            );
          }

          return ListView.builder(
            reverse: true,
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              print("The session line 35");
              print(session.toMap());
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  leading: Icon(
                    session.synced ? Icons.cloud_done : Icons.cloud_off,
                    color: session.synced ? Colors.green : Colors.orange,
                  ),
                  title: Text('Session ${session.sessionId.substring(0, 8)}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   '${DateFormat('yyyy-MM-dd HH:mm').format(session.endTime!).toString()??""}'),
                    //
                    //
                    // .toString()} - ${session.endTime?.toString() ?? 'Active'}',
                    //   ),
                      Text(
                        '${DateFormat('dd-yy-MMMM HH:mm').format(session.startTime).toString()} - ${session.endTime ==null ?
                        'Active':'${DateFormat('dd-yy-MMMM HH:mm').format(session.endTime!).toString()}'
                        }',
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    // Navigate to map view for this session
                  await  trackingProvider.loadSessionLocations(session.sessionId);
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>
                    MapScreen()));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}