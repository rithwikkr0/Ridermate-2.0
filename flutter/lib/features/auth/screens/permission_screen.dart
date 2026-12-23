import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart' as permission;
import '../../../core/router/app_router.dart';

class PermissionScreen extends StatelessWidget {
  const PermissionScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Location access')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.route_outlined,
              size: 54,
              color: Color(0xffff7300),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Record your route',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          const Text(
            'RiderMate uses your location to record distance and route points. For an SOS, your location can be included if you choose to share it.',
          ),
          const SizedBox(height: 16),
          const Text(
            'You can still browse saved rides without location access.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () async {
              final opened = await permission.openAppSettings();
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Open Android settings and choose Apps, then RiderMate.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Open app settings'),
          ),
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Continue without location'),
          ),
          const ExpansionTile(
            title: Text('Other permissions'),
            childrenPadding: EdgeInsets.all(12),
            children: [
              Text(
                'Notifications show reminders. Camera access lets you add photos. SMS and calls require separate permissions for live alerts.',
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
