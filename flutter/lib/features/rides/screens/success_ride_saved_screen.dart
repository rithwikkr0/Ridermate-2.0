import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/ride_controller.dart';
import '../models/ride_engine_model.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../core/router/app_router.dart';

String rideDistance(double km) =>
    km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(2)} km';
String rideComparison(RideEngineModel ride, List<RideEngineModel> history) {
  final prior =
      history
          .where(
            (r) =>
                r.userId == ride.userId &&
                r.startTime.isBefore(ride.startTime) &&
                r.duration.inSeconds > 0 &&
                r.id != ride.id &&
                r.status == RideStatus.completed,
          )
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));
  if (prior.length < 5) {
    return 'Five earlier completed rides are needed for a speed comparison.';
  }
  final mean =
      prior.take(5).fold<double>(0, (total, r) => total + r.averageSpeedKmh) /
      5;
  return 'Average speed on this ride was ${ride.averageSpeedKmh.toStringAsFixed(1)} km/h. The previous five rides averaged ${mean.toStringAsFixed(1)} km/h.';
}

class SuccessRideSavedScreen extends StatelessWidget {
  const SuccessRideSavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ride = context.watch<RideController>().selectedRide;
    return Scaffold(
      appBar: AppBar(title: const Text('Ride record')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (ride == null || ride.status != RideStatus.completed)
              const Text('Choose a completed ride from history.')
            else ...[
              const Icon(Icons.save_outlined, size: 54),
              const SizedBox(height: 16),
              Text(
                'Saved locally',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Text(
                'This ride is stored on this device. Cloud sync is unconfirmed.',
              ),
              const SizedBox(height: 24),
              Text(ride.title),
              Text(
                'Distance · ${rideDistance(ride.distanceKm)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Duration · ${GeoUtils.formatDuration(ride.duration.inMilliseconds)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.push(AppRoutes.rideSummary),
                child: const Text('Ride details'),
              ),
            ],
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.rideHistory),
              child: const Text('Ride history'),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class LocalRideInsights extends StatelessWidget {
  const LocalRideInsights({super.key});
  @override
  Widget build(BuildContext context) {
    final rides =
        context
            .watch<RideController>()
            .rides
            .where((r) => r.status == RideStatus.completed)
            .toList()
          ..sort((a, b) => b.startTime.compareTo(a.startTime));
    final distance = rides.fold<double>(0, (d, r) => d + r.distanceKm);
    return Scaffold(
      appBar: AppBar(title: const Text('Ride insights')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          if (rides.isEmpty)
            const Text('No completed rides yet.')
          else ...[
            Text(
              rideDistance(distance),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            Text('Total distance over ${rides.length} saved rides'),
            const Divider(height: 36),
            Text(rideComparison(rides.first, rides)),
          ],
          const SizedBox(height: 22),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.rideHistory),
            child: const Text('Open history'),
          ),
        ],
      ),
    );
  }
}
