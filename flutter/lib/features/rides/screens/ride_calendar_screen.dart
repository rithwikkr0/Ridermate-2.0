import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/router/app_router.dart';
import '../controllers/ride_controller.dart';
import '../models/ride_engine_model.dart';

class RideCalendarScreen extends StatefulWidget {
  const RideCalendarScreen({super.key});

  @override
  State<RideCalendarScreen> createState() => _RideCalendarScreenState();
}

class _RideCalendarScreenState extends State<RideCalendarScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rideController = context.watch<RideController>();
    final allRides = rideController.rides;

    // Filter rides for displayed month
    final monthRides = allRides.where((r) =>
        r.startTime.year == _displayedMonth.year &&
        r.startTime.month == _displayedMonth.month).toList();

    // Days in displayed month
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    // Set of days that have at least one ride
    final rideDays = monthRides.map((r) => r.startTime.day).toSet();

    // Selected day rides
    final selectedDayRides = allRides.where((r) =>
        r.startTime.year == _selectedDate.year &&
        r.startTime.month == _selectedDate.month &&
        r.startTime.day == _selectedDate.day).toList();

    final monthLabel = '${_months[_displayedMonth.month - 1]} ${_displayedMonth.year}';
    final selectedDayLabel = 'Rides on ${_selectedDate.day} ${_months[_selectedDate.month - 1].substring(0, 3)}';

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
          onPressed: () => context.pop(),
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
                100, // bottom nav clearance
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
                              icon: const Icon(Icons.chevron_left, color: AppColors.onSurface),
                              onPressed: _previousMonth,
                            ),
                            Text(monthLabel, style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                            IconButton(
                              icon: const Icon(Icons.chevron_right, color: AppColors.onSurface),
                              onPressed: _nextMonth,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Weekdays header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) => 
                            Text(day, style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant))
                          ).toList(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // Days grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                          itemCount: daysInMonth,
                          itemBuilder: (context, index) {
                            final day = index + 1;
                            final hasRide = rideDays.contains(day);
                            final isSelected = _selectedDate.year == _displayedMonth.year &&
                                _selectedDate.month == _displayedMonth.month &&
                                _selectedDate.day == day;

                            return InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                setState(() {
                                  _selectedDate = DateTime(_displayedMonth.year, _displayedMonth.month, day);
                                });
                              },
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
                                      style: AppTextStyles.bodyMd(color: isSelected ? Colors.white : AppColors.onSurface),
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
                  Text(selectedDayLabel, style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                  const SizedBox(height: AppSpacing.md),
                  if (selectedDayRides.isEmpty)
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Center(
                        child: Text(
                          'No rides recorded on this date.',
                          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                        ),
                      ),
                    ).animate().fadeIn(duration: 200.ms)
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: selectedDayRides.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final ride = selectedDayRides[index];
                        return _buildRideDetailCard(context, rideController, ride);
                      },
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideDetailCard(BuildContext context, RideController controller, RideEngineModel ride) {
    final title = ride.title.isNotEmpty ? ride.title : 'Ride on ${ride.startTime.day}/${ride.startTime.month}';
    final distanceStr = '${ride.distanceKm.toStringAsFixed(1)} KM';
    final speedStr = '${ride.averageSpeedKmh.toStringAsFixed(1)} KM/H';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        controller.selectRide(ride);
        context.push(AppRoutes.rideSummary);
      },
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.statLabel(color: AppColors.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant, size: 18),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DISTANCE', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                      Text(distanceStr, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AVG SPEED', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                      Text(speedStr, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
