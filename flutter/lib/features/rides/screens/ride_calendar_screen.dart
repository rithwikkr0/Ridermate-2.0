import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/router/app_router.dart';
import '../controllers/ride_controller.dart';
import '../models/ride_engine_model.dart';
import 'success_ride_saved_screen.dart';

class RideCalendarScreen extends StatefulWidget {
  const RideCalendarScreen({super.key});

  @override
  State<RideCalendarScreen> createState() => _RideCalendarScreenState();
}

class _RideCalendarScreenState extends State<RideCalendarScreen> {
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  int _daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final rides = context
        .watch<RideController>()
        .rides
        .where((r) => r.status == RideStatus.completed)
        .toList();
    final dayCount = _daysInMonth(_visibleMonth);
    final leadingEmpty = DateTime(_visibleMonth.year, _visibleMonth.month, 1).weekday - 1;
    final selectedRides = rides
        .where((r) => _sameDay(r.startTime.toLocal(), _selectedDate))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: AppColors.surfaceDark.withValues(alpha: 0.6),
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurfaceVariant),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        title: Text('Ride Calendar', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.7, -0.4),
                radius: 1.2,
                colors: [Color(0x0DFF6B00), Colors.transparent],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.marginMobile,
                AppSpacing.md,
                AppSpacing.marginMobile,
                100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Previous month',
                              icon: const Icon(Icons.chevron_left, color: AppColors.onSurface),
                              onPressed: () => setState(() {
                                _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                              }),
                            ),
                            Text(
                              '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                              style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                            ),
                            IconButton(
                              tooltip: 'Next month',
                              icon: const Icon(Icons.chevron_right, color: AppColors.onSurface),
                              onPressed: () => setState(() {
                                _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                              .map((day) => Text(day, style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)))
                              .toList(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                          itemCount: leadingEmpty + dayCount,
                          itemBuilder: (context, index) {
                            if (index < leadingEmpty) return const SizedBox.shrink();
                            final day = index - leadingEmpty + 1;
                            final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
                            final hasRide = rides.any((r) => _sameDay(r.startTime.toLocal(), date));
                            final isSelected = _sameDay(date, _selectedDate);

                            return InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => setState(() => _selectedDate = date),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? AppColors.circuitOrange : Colors.transparent,
                                ),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      day.toString(),
                                      style: AppTextStyles.bodyMd(
                                        color: isSelected ? Colors.white : AppColors.onSurface,
                                      ),
                                    ),
                                    if (hasRide && !isSelected)
                                      Container(
                                        margin: const EdgeInsets.only(top: 2),
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: AppColors.circuitOrange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Rides on ${_months[_selectedDate.month - 1]} ${_selectedDate.day}',
                    style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (selectedRides.isEmpty)
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'No saved rides on this date.',
                        style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                      ),
                    )
                  else
                    for (final ride in selectedRides) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          context.read<RideController>().selectRide(ride);
                          context.push(AppRoutes.rideSummary);
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ride.title, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('DISTANCE', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                                        Text(rideDistance(ride.distanceKm), style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('AVG SPEED', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                                        Text('${ride.averageSpeedKmh.toStringAsFixed(1)} KM/H', style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
