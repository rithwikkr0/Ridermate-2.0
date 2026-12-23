import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../controllers/ride_controller.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../core/router/app_router.dart';
import 'success_ride_saved_screen.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});
  @override
  State<RideHistoryScreen> createState() => _RideHistoryState();
}

class _RideHistoryState extends State<RideHistoryScreen> {
  int days = 0;
  @override
  Widget build(BuildContext context) {
    final c = context.watch<RideController>();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final entries = c.rides
        .where((r) => days == 0 || r.startTime.isAfter(cutoff))
        .toList();
    final total = entries.fold<double>(0, (sum, r) => sum + r.distanceKm);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/ride'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Ride history'),
        actions: [
          IconButton(
            tooltip: 'Notes and memories',
            onPressed: () => context.push(AppRoutes.memories),
            icon: const Icon(Icons.photo_library_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: entries.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final period in [
                        (0, 'All'),
                        (7, '7 days'),
                        (30, '30 days'),
                        (365, 'Year'),
                      ])
                        ChoiceChip(
                          showCheckmark: false,
                          label: Text(period.$2),
                          selected: days == period.$1,
                          onSelected: (_) => setState(() => days = period.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${rideDistance(total)} · ${entries.length} ${entries.length == 1 ? "ride" : "rides"}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  if (entries.isEmpty)
                    Text(
                      days == 0
                          ? 'No saved rides yet. Start a ride to build your history.'
                          : 'No rides in this period. Choose All to view older rides.',
                    ),
                ],
              );
            }
            final ride = entries[i - 1];
            return Card(
              child: InkWell(
                onTap: () {
                  c.selectRide(ride);
                  context.push(AppRoutes.rideSummary);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          Text(rideDistance(ride.distanceKm)),
                          Text(
                            GeoUtils.formatDuration(
                              ride.duration.inMilliseconds,
                            ),
                          ),
                          Text(
                            '${ride.averageSpeedKmh.toStringAsFixed(1)} km/h',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 16),
                          SizedBox(width: 6),
                          Expanded(child: Text('Saved locally')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
