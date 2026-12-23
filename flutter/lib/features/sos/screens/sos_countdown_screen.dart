import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../safety/controllers/sos_controller.dart';
import '../../rides/controllers/ride_controller.dart';

class SosCountdownScreen extends StatefulWidget {
  final bool start;
  const SosCountdownScreen({super.key, this.start = true});

  @override
  State<SosCountdownScreen> createState() => _SosCountdownScreenState();
}

class _SosCountdownScreenState extends State<SosCountdownScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.start) return;
      final rideController = context.read<RideController>();
      final isRideActive = rideController.isRideActive;
      final currentRide = rideController.currentRide;

      context.read<SosController>().triggerSos(
        rideId: isRideActive ? currentRide?.id : null,
        rideDistanceKm: isRideActive ? currentRide?.distanceKm : null,
        rideDuration: isRideActive ? currentRide?.duration : null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final sosController = context.watch<SosController>();
    final isEmergencyActive =
        sosController.sosState == SosState.activeEmergency;
    final contacts = sosController.targets;
    final primary = contacts.where((c) => c.isPrimary).firstOrNull;

    if (isEmergencyActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          context.pushReplacement('/sos/tracking');
        }
      });
    }

    final targetNames = primary != null
        ? '${primary.name} (${primary.phoneNumber})'
        : (contacts.isNotEmpty
              ? contacts.map((c) => c.name).join(', ')
              : 'No contacts configured');

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) sosController.cancelSos();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF990014),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(68),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xff990014),
              ),
              onPressed: isEmergencyActive
                  ? null
                  : () {
                      sosController.cancelSos();
                      context.pop();
                    },
              child: const Text(
                'Cancel SOS',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        body: Container(
          width: double.infinity,
          color: const Color(0xff990014),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Emergency SOS',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineLg(
                      color: Colors.white,
                    ).copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sosController.simulation
                        ? 'Test only. No calls or messages.'
                        : 'Automatic alerts start when time runs out.',
                    style: AppTextStyles.bodyMd(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Countdown Circle
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${sosController.countdownSeconds}',
                          style: AppTextStyles.displayStat(
                            color: Colors.white,
                          ).copyWith(fontSize: 72),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Target Contact Display
                  Text(
                    'Emergency contact',
                    style: AppTextStyles.labelCapsSm(color: Colors.white70),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    targetNames,
                    style: AppTextStyles.headlineSm(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
