import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/real_map_view.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/motorcycle.dart';
import '../../rides/models/ride_engine_model.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/rm_scroll_body.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../garage/controllers/garage_controller.dart';
import '../../rides/controllers/ride_controller.dart';
import '../../safety/controllers/sos_controller.dart';
import '../../safety/models/emergency_contact_model.dart';

class DashboardScreen extends StatelessWidget {
  final bool shellReservesNavigation;
  const DashboardScreen({super.key, this.shellReservesNavigation = false});
  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>().userOrDefault;
    final first = profile.fullName.trim().split(' ').first;
    final bike = context.watch<GarageController?>()?.primaryVehicle;
    final rides = context.watch<RideController?>();
    final last = rides?.rides.firstOrNull;
    final sos = context.watch<SosController>();
    final colors = Theme.of(context).colorScheme;
    final test = sos.options['test'] != false;
    final ready = personalNumber(sos.primaryContact?.phoneNumber ?? '') != null;
    final next = bike?.nextServiceDate;
    final accessory = sos.handlebarButton;
    final greeting = first.isEmpty || first == 'RiderMate'
        ? 'Ready to ride?'
        : 'Hi, $first';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: RmScrollBody(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'RiderMate',
                                style: TextStyle(
                                  color: colors.brightness == Brightness.dark
                                      ? AppColors.circuitOrange
                                      : const Color(0xff9c4200),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 21,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Notifications',
                              onPressed: () =>
                                  context.push(AppRoutes.notifications),
                              icon: const Icon(Icons.notifications_outlined),
                            ),
                          ],
                        ),
                        Text(
                          greeting,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        if (context.read<RideController?>() != null &&
                            !shellReservesNavigation)
                          const _RideDeck(),
                        Material(
                          color: colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push(AppRoutes.garage),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bike == null
                                              ? 'Your garage'
                                              : 'Primary vehicle',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          bike == null
                                              ? '+ Add vehicle'
                                              : '${bike.brand} ${bike.model}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (next != null)
                                          Text(
                                            'Service due ${next.toLocal().toString().split(" ").first}',
                                          ),
                                      ],
                                    ),
                                  ),
                                  const Flexible(child: Motorcycle(height: 66)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.circuitOrange,
                            foregroundColor: Colors.black,
                            minimumSize: const Size.fromHeight(58),
                          ),
                          onPressed: () => context.push(AppRoutes.liveRide),
                          icon: const Icon(Icons.two_wheeler),
                          label: Text(
                            rides?.isTracking == true
                                ? 'Resume ride'
                                : 'Start ride',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ShortcutRow(
                          Icons.shield_outlined,
                          'Safety settings',
                          test
                              ? 'Test mode · no alerts'
                              : !ready
                              ? 'Choose a primary contact'
                              : 'Review permissions',
                          AppRoutes.safetySettings,
                        ),
                        const ShortcutRow(
                          Icons.timer_outlined,
                          'Arrival check-in',
                          null,
                          '/safety/arrival',
                        ),
                        _LastRide(last),
                        if (!shellReservesNavigation) const _Hubs(),
                        if (accessory.pairedId != null)
                          ListenableBuilder(
                            listenable: accessory,
                            builder: (_, _) => ShortcutRow(
                              Icons.bluetooth,
                              'Handlebar button',
                              accessory.connected
                                  ? 'Connected'
                                  : 'Disconnected',
                              '/safety/handlebar',
                            ),
                          ),
                        const ShortcutRow(
                          Icons.cloud_outlined,
                          'Weather',
                          null,
                          AppRoutes.weather,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    8,
                    18,
                    shellReservesNavigation ? 12 : 100,
                  ),
                  child: const DashboardSos(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RideDeck extends StatelessWidget {
  const _RideDeck();
  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff58311f), Color(0xff201f24), Color(0xff0e1014)],
        ),
        border: Border.all(color: const Color(0x88ff8129)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x27ff6800),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            onTap: () => context.push(AppRoutes.coach),
            leading: const Icon(Icons.auto_awesome, color: Colors.orange),
            title: const Text(
              'RiderMate AI Copilot',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.orange,
            ),
          ),
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            child: SizedBox(
              height: 170,
              child: RealMapView(showControls: false),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.routePlanning),
                    child: const Text(
                      'Plan route',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.push(AppRoutes.liveGroupMap),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.circuitOrange,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Group ride'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return MediaQuery.disableAnimationsOf(context)
        ? card
        : card.animate().fadeIn(duration: 300.ms).slideY(begin: 0.06);
  }
}

class _Hubs extends StatelessWidget {
  const _Hubs();
  @override
  Widget build(BuildContext context) => GlassCard(
    elevated: true,
    child: Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final entry in const [
          (Icons.explore, 'Ride hub', '/ride'),
          (Icons.workspace_premium, 'Pro', '/pro'),
          (Icons.groups, 'Squads', AppRoutes.squads),
          (Icons.mail, 'Invites', '/invite'),
          (Icons.groups, 'Group map', AppRoutes.liveGroupMap),
          (Icons.people, 'Friends', AppRoutes.friends),
          (Icons.shield, 'Safety', AppRoutes.safety),
          (Icons.calendar_month, 'Calendar', AppRoutes.rideCalendar),
          (Icons.insights, 'Insights', '/ride-insights'),
          (Icons.bar_chart, 'Analytics', AppRoutes.analyticsHub),
          (Icons.emoji_events, 'Awards', AppRoutes.achievements),
          (Icons.headset_mic, 'Assistant', '/assistant'),
          (Icons.bluetooth, 'Devices', '/safety/handlebar'),
          (Icons.speed, 'Ride HUD', AppRoutes.rideHud),
          (Icons.history, 'History', AppRoutes.rideHistory),
        ])
          SizedBox(
            width: 92,
            child: TextButton(
              onPressed: () => context.push(entry.$3),
              child: Column(
                children: [
                  Icon(entry.$1, color: AppColors.circuitOrange),
                  Text(
                    entry.$2,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class ShortcutRow extends StatelessWidget {
  final IconData icon;
  final String title, route;
  final String? subtitle;
  const ShortcutRow(
    this.icon,
    this.title,
    this.subtitle,
    this.route, {
    super.key,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push(route),
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20),
        ],
      ),
    ),
  );
}

class _LastRide extends StatelessWidget {
  const _LastRide(this.ride);
  final RideEngineModel? ride;
  @override
  Widget build(BuildContext context) {
    final r = ride;
    final theme = Theme.of(context);
    if (r == null) {
      return const ShortcutRow(
        Icons.history,
        'Ride history',
        'Your first saved ride will appear here.',
        AppRoutes.rideHistory,
      );
    }
    final seconds = r.duration.inSeconds;
    final km = r.distanceKm;
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.push(AppRoutes.rideHistory),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Last ride',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.arrow_forward, size: 20),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 10,
                children: [
                  for (final item in [
                    (
                      km < 1
                          ? '${(km * 1000).round()} m'
                          : '${km.toStringAsFixed(2)} km',
                      'Distance',
                    ),
                    (
                      seconds < 60
                          ? '$seconds s'
                          : '${seconds ~/ 60}m ${seconds % 60}s',
                      'Duration',
                    ),
                    if (r.averageSpeedKmh.isFinite)
                      (
                        '${r.averageSpeedKmh.toStringAsFixed(1)} km/h',
                        'Average',
                      ),
                    if (r.maxSpeedKmh.isFinite &&
                        r.maxSpeedKmh >= r.averageSpeedKmh &&
                        r.maxSpeedKmh >= 0.05)
                      ('${r.maxSpeedKmh.toStringAsFixed(1)} km/h', 'Maximum'),
                  ])
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$1,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(item.$2, style: theme.textTheme.bodySmall),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RideHub extends StatelessWidget {
  const RideHub({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Ride',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.circuitOrange,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => context.push(AppRoutes.liveRide),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  context.watch<RideController>().isTracking
                      ? 'Resume ride'
                      : 'Start solo ride',
                ),
              ),
              const SizedBox(height: 12),
              _LastRide(context.watch<RideController>().rides.firstOrNull),
              const SizedBox(height: 18),
              Text(
                'Plan a trip',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const ShortcutRow(
                Icons.map_outlined,
                'Plan a route',
                'GPS and directions',
                AppRoutes.routePlanning,
              ),
              const ShortcutRow(
                Icons.groups,
                "Group map",
                "Local session",
                AppRoutes.liveGroupMap,
              ),
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                leading: const Icon(Icons.groups_outlined),
                title: const Text('Group riding'),
                children: const [
                  ShortcutRow(
                    Icons.groups_outlined,
                    'Groups and squads',
                    null,
                    AppRoutes.squads,
                  ),
                  ShortcutRow(
                    Icons.person_add_outlined,
                    'Riding friends',
                    null,
                    AppRoutes.friends,
                  ),
                ],
              ),
              const ShortcutRow(
                Icons.tips_and_updates_outlined,
                'Ride assistant',
                null,
                AppRoutes.coach,
              ),
              const Divider(),
              if (context.watch<RideController>().rides.isNotEmpty)
                const ShortcutRow(
                  Icons.history,
                  'All rides',
                  null,
                  AppRoutes.rideHistory,
                ),
              const ShortcutRow(
                Icons.insights,
                'Ride insights',
                null,
                '/ride-insights',
              ),
              const ShortcutRow(
                Icons.photo_library_outlined,
                'Notes and memories',
                null,
                AppRoutes.memories,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class DashboardSos extends StatelessWidget {
  const DashboardSos({super.key});
  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    final test = sos.options['test'] != false;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xffc62828),
          foregroundColor: Colors.white,
        ),
        icon: const Icon(Icons.emergency),
        label: FittedBox(
          child: Text(
            test ? 'SOS · TEST' : 'SOS',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 21),
          ),
        ),
        onPressed: () {
          if (sos.sosState == SosState.countdown) return;
          if (sos.sosState == SosState.activeEmergency) {
            context.push('/sos/tracking');
            return;
          }
          sos.triggerSos();
          context.push(AppRoutes.sos);
        },
      ),
    );
  }
}

class RiderHelp extends StatelessWidget {
  const RiderHelp({super.key, this.weather = false});
  final bool weather;
  @override
  Widget build(BuildContext context) {
    final rides = context.watch<RideController>().rides;
    final sos = context.watch<SosController>();
    return Scaffold(
      appBar: AppBar(title: Text(weather ? 'Weather' : 'Ride assistant')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (weather) ...[
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 20),
            const Text(
              'No verified local forecast is available. Check current conditions before riding.',
            ),
          ] else ...[
            const Text(
              'Local suggestions',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            const SizedBox(height: 10),
            const Text(
              'Based on your saved rides and SOS settings. No AI service is connected.',
            ),
            if (sos.options['test'] != false || sos.primaryContact == null)
              const ShortcutRow(
                Icons.shield_outlined,
                'Check SOS setup',
                'Review your primary contact and test mode.',
                AppRoutes.safetySettings,
              ),
            if (rides.isEmpty)
              const ShortcutRow(
                Icons.route_outlined,
                'Plan your first ride',
                null,
                AppRoutes.routePlanning,
              )
            else
              const ShortcutRow(
                Icons.insights,
                'Review saved rides',
                null,
                '/ride-insights',
              ),
            const ShortcutRow(
              Icons.timer_outlined,
              'Set an arrival check-in',
              null,
              '/safety/arrival',
            ),
          ],
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Home'),
          ),
        ],
      ),
    );
  }
}
