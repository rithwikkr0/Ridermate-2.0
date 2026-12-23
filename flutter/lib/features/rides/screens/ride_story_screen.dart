import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../controllers/ride_controller.dart';
import 'success_ride_saved_screen.dart';

class RideStoryScreen extends StatelessWidget {
  const RideStoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ride = context.watch<RideController>().selectedRide;
    final dateText = ride == null
        ? ''
        : '${ride.startTime.toLocal().year}-${ride.startTime.toLocal().month.toString().padLeft(2, '0')}-${ride.startTime.toLocal().day.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF282A2B), Color(0xFF121414)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          CustomPaint(painter: _StoryDecorationPainter(), size: Size.infinite),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.marginMobile),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => context.canPop() ? context.pop() : context.go('/rides'),
                      ),
                      Text('RiderMate', style: AppTextStyles.labelCaps(color: Colors.white.withValues(alpha: 0.5))),
                    ],
                  ),
                  const Spacer(),
                  if (ride == null)
                    Text(
                      'Select a completed ride from history to view its story.',
                      style: AppTextStyles.headlineMd(color: Colors.white70),
                    )
                  else ...[
                    Text(ride.title, style: AppTextStyles.headlineLg(color: Colors.white)).animate().fadeIn().slideX(),
                    const SizedBox(height: AppSpacing.sm),
                    Text(dateText, style: AppTextStyles.bodyMd(color: Colors.white.withValues(alpha: 0.7))).animate().fadeIn(delay: 100.ms).slideX(),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DISTANCE', style: AppTextStyles.labelCaps(color: AppColors.circuitOrange)),
                            Text(rideDistance(ride.distanceKm), style: AppTextStyles.displayStat(color: Colors.white).copyWith(fontSize: 40)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('AVG SPEED', style: AppTextStyles.labelCaps(color: AppColors.circuitOrange)),
                            Text('${ride.averageSpeedKmh.toStringAsFixed(1)} km/h', style: AppTextStyles.displayStat(color: Colors.white).copyWith(fontSize: 40)),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                  ],
                  const Spacer(),
                  if (ride != null)
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        text: 'Share Ride Summary',
                        onPressed: () {
                          Share.share(
                            '${ride.title} ($dateText) — ${rideDistance(ride.distanceKm)} · Avg ${ride.averageSpeedKmh.toStringAsFixed(1)} km/h (RiderMate 2.0)',
                          );
                        },
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryDecorationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.circuitOrange.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 180, paint);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.8), 140, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
