import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/real_map_view.dart';
import '../../../core/widgets/rm_scroll_body.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/location_service.dart';
import '../../../core/errors/result.dart';
import '../../../core/errors/app_error.dart';
import '../models/navigation_route_model.dart';
import '../models/group_ride_model.dart';
import '../services/osrm_routing_service.dart';
import '../services/mock_place_search_service.dart';
import '../../../features/rides/controllers/ride_controller.dart';

class RoutePlanningScreen extends StatefulWidget {
  final String? startTitle;
  final double? startLat;
  final double? startLng;
  final String? destTitle;
  final double? destLat;
  final double? destLng;

  const RoutePlanningScreen({
    super.key,
    this.startTitle,
    this.startLat,
    this.startLng,
    this.destTitle,
    this.destLat,
    this.destLng,
  });

  @override
  State<RoutePlanningScreen> createState() => _RoutePlanningScreenState();
}

class _RoutePlanningScreenState extends State<RoutePlanningScreen> {
  final OsrmRoutingService _routingService = OsrmRoutingService();
  final DeviceLocationService _locationService = const DeviceLocationService();

  RideMode _selectedMode = RideMode.solo;
  NavigationRouteModel? _calculatedRoute;
  List<LatLng> _routePolyline = [];
  bool _isLoadingRoute = false;

  String _startName = 'Current Location';
  double _startLat = 0.0;
  double _startLng = 0.0;
  bool _isStartCurrentLocation = true;

  String _destinationName = 'Choose destination';
  double _destLat = 0.0;
  double _destLng = 0.0;

  @override
  void initState() {
    super.initState();

    if (widget.startTitle != null && widget.startTitle!.isNotEmpty) {
      _startName = widget.startTitle!;
      _isStartCurrentLocation =
          _startName == 'Current Location' ||
          _startName == 'Current GPS Location';
    }
    if (widget.startLat != null && widget.startLng != null) {
      _startLat = widget.startLat!;
      _startLng = widget.startLng!;
    }

    if (widget.destTitle != null && widget.destTitle!.isNotEmpty) {
      _destinationName = widget.destTitle!;
    }
    if (widget.destLat != null && widget.destLng != null) {
      _destLat = widget.destLat!;
      _destLng = widget.destLng!;
    }

    _calculateRoute();
  }

  Future<void> _calculateRoute() async {
    setState(() {
      _isLoadingRoute = true;
      _calculatedRoute = null;
      _routePolyline = [];
    });

    double actualStartLat = _startLat;
    double actualStartLng = _startLng;

    try {
      if (_destLat == 0 && _destLng == 0) return;
      if (_isStartCurrentLocation ||
          (actualStartLat == 0.0 && actualStartLng == 0.0)) {
        try {
          final currentPos = await _locationService
              .getCurrentLocation()
              .timeout(
                const Duration(seconds: 4),
                onTimeout: () =>
                    Result.failure(const LocationError('Location timeout')),
              );
          if (currentPos.isSuccess &&
              currentPos.dataOrNull != null &&
              currentPos.dataOrNull!.isValid) {
            actualStartLat = currentPos.dataOrNull!.latitude;
            actualStartLng = currentPos.dataOrNull!.longitude;
          } else {
            return;
          }
        } catch (_) {
          return;
        }
      }

      final routes = await _routingService
          .planRoutes(
            startLat: actualStartLat,
            startLng: actualStartLng,
            destLat: _destLat,
            destLng: _destLng,
          )
          .timeout(const Duration(seconds: 6), onTimeout: () => []);

      if (!mounted) return;

      if (routes.isNotEmpty) {
        final primaryRoute = routes.first;
        final polyline = primaryRoute.points
            .map((p) => LatLng(p.latitude, p.longitude))
            .toList();

        setState(() {
          _startLat = actualStartLat;
          _startLng = actualStartLng;
          _calculatedRoute = primaryRoute;
          _routePolyline = polyline;
        });
      }
    } catch (e) {
      debugPrint('[RoutePlanning] Route calculation error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRoute = false;
        });
      }
    }
  }

  void _swapLocations() {
    setState(() {
      final tempName = _startName;
      final tempLat = _startLat;
      final tempLng = _startLng;

      _startName = _destinationName;
      _startLat = _destLat;
      _startLng = _destLng;
      _isStartCurrentLocation = false;

      _destinationName = tempName;
      _destLat = tempLat;
      _destLng = tempLng;
    });

    _calculateRoute();
  }

  void _startRide() {
    if (_selectedMode == RideMode.solo) {
      // Start the real ride engine, then navigate to the ride tracking HUD
      final rideCtrl = context.read<RideController>();
      rideCtrl.startRide(
        mode: 'solo',
        origin: _startName,
        destination: _destinationName,
      );
      context.push(AppRoutes.liveRide);
    } else {
      context.push(AppRoutes.liveGroupMap);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go("/ride"),
        ),
        actions: [
          IconButton(
            tooltip: 'Group map',
            icon: const Icon(Icons.groups),
            onPressed: () => context.push(AppRoutes.liveGroupMap),
          ),
        ],
        title: Text('Route Planning', style: AppTextStyles.headlineMd()),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, bounds) => Stack(
          children: [
            // Real OpenStreetMap View with OSRM Route Polyline
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: bounds.maxHeight * 0.40,
              child: RealMapView(
                initialZoom: 13.0,
                showControls: true,
                followUserLocation: false,
                polylinePoints: _routePolyline,
                extraMarkers: [
                  if (_destLat != 0.0 && _destLng != 0.0)
                    Marker(
                      point: LatLng(_destLat, _destLng),
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.circuitOrange,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black45, blurRadius: 6),
                          ],
                        ),
                        child: const Icon(
                          Icons.flag_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Route Planning Panel
            Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: bounds.maxHeight * 0.60,
                    padding: const EdgeInsets.all(AppSpacing.marginMobile),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark.withValues(alpha: 0.92),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      border: Border(
                        top: BorderSide(color: AppColors.glassBorder),
                      ),
                    ),
                    child: RmScrollBody(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 110),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mode Selector (Solo vs Group Ride)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildModeChip(
                                    mode: RideMode.solo,
                                    label: 'SOLO RIDE',
                                    icon: Icons.person,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _buildModeChip(
                                    mode: RideMode.group,
                                    label: 'GROUP RIDE',
                                    icon: Icons.groups_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // FROM and TO Cards with Swap Button ⇅
                            GlassCard(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        // FROM Field
                                        InkWell(
                                          onTap: () async {
                                            final result = await context
                                                .push<PlaceItem>(
                                                  '${AppRoutes.searchDest}?mode=origin',
                                                );
                                            if (result != null && mounted) {
                                              setState(() {
                                                _startName = result.title;
                                                _isStartCurrentLocation =
                                                    result.id == 'current_gps';
                                                _startLat = result.latitude;
                                                _startLng = result.longitude;
                                              });
                                              _calculateRoute();
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.my_location,
                                                  color:
                                                      AppColors.circuitOrange,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'FROM',
                                                        style: AppTextStyles.labelCapsSm(
                                                          color: AppColors
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                      Text(
                                                        _startName,
                                                        style:
                                                            AppTextStyles.bodyLg(
                                                              color: AppColors
                                                                  .onSurface,
                                                            ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const Divider(
                                          color: Colors.white10,
                                          height: 1,
                                        ),
                                        // TO Field
                                        InkWell(
                                          onTap: () async {
                                            final result = await context
                                                .push<PlaceItem>(
                                                  '${AppRoutes.searchDest}?mode=destination',
                                                );
                                            if (result != null && mounted) {
                                              setState(() {
                                                _destinationName = result.title;
                                                _destLat = result.latitude;
                                                _destLng = result.longitude;
                                              });
                                              _calculateRoute();
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.place,
                                                  color: Colors.redAccent,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'TO',
                                                        style: AppTextStyles.labelCapsSm(
                                                          color: AppColors
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                      Text(
                                                        _destinationName,
                                                        style:
                                                            AppTextStyles.bodyLg(
                                                              color: AppColors
                                                                  .onSurface,
                                                            ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Swap Button ⇅
                                  IconButton(
                                    icon: const Icon(
                                      Icons.swap_vert_rounded,
                                      color: AppColors.circuitOrange,
                                      size: 30,
                                    ),
                                    onPressed: _swapLocations,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: AppSpacing.md),

                            // OSRM Calculated Stats & Details
                            if (_isLoadingRoute)
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: AppSpacing.lg,
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.circuitOrange,
                                  ),
                                ),
                              )
                            else if (_calculatedRoute != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildStatTile(
                                        'DISTANCE',
                                        '${_calculatedRoute!.distanceKm} km',
                                      ),
                                      _buildStatTile(
                                        'ETA',
                                        '${_calculatedRoute!.estimatedDuration.inMinutes} min',
                                      ),
                                      _buildStatTile(
                                        'ROUTING',
                                        _calculatedRoute!.id != 'osrm_fallback'
                                            ? 'OpenStreetMap OSRM'
                                            : 'Estimate only',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.circuitOrange,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        elevation: 4,
                                      ),
                                      onPressed: _startRide,
                                      child: Text(
                                        _selectedMode == RideMode.solo
                                            ? 'START SOLO RIDE'
                                            : 'PROCEED TO GROUP RIDE',
                                        style: AppTextStyles.headlineMd(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                _destLat == 0 && _destLng == 0
                                    ? 'Choose a destination to calculate a route.'
                                    : 'Route unavailable. Check location or choose a starting point.',
                                style: AppTextStyles.bodyMd(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeChip({
    required RideMode mode,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.circuitOrange.withValues(alpha: 0.2)
              : AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.circuitOrange : AppColors.glassBorder,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.circuitOrange
                  : AppColors.onSurfaceVariant,
              size: 18,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.labelCaps().copyWith(
                    color: isSelected
                        ? AppColors.circuitOrange
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.headlineMd(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
