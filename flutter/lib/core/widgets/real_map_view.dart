import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as platform;

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_spacing.dart';
import '../widgets/glass_card.dart';
import '../services/location_service.dart';
import '../models/ride_point_model.dart';
import '../errors/app_error.dart';
import '../../features/maps/models/map_theme.dart';

/// RiderMate 2.0 — Real Map Component powered by OpenStreetMap & FlutterMap.
/// Displays real hardware GPS device location marker, heading arrow, accuracy circle,
/// follow mode, recenter controls, tile load error handling, and permission banners.
class RealMapView extends StatefulWidget {
  final double initialZoom;
  final bool showRecenterButton;
  final bool showControls;
  final bool followUserLocation;
  final Widget? overlayChild;
  final List<LatLng>? polylinePoints;
  final List<Marker>? extraMarkers;

  const RealMapView({
    super.key,
    this.initialZoom = 15.0,
    this.showRecenterButton = true,
    this.showControls = true,
    this.followUserLocation = true,
    this.overlayChild,
    this.polylinePoints,
    this.extraMarkers,
  });

  @override
  State<RealMapView> createState() => _RealMapViewState();
}

class _RealMapViewState extends State<RealMapView> with WidgetsBindingObserver {
  final MapController _mapController = MapController();
  final DeviceLocationService _locationService = const DeviceLocationService();

  StreamSubscription<RidePointModel>? _locationSubscription;
  RidePointModel? _currentLocation;
  bool _isFollowingUser = true;

  bool _isGpsEnabled = true;
  LocationPermission _permissionStatus = LocationPermission.whileInUse;
  // ignore: unused_field
  String? _errorMessage;
  bool _hasTileError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isFollowingUser = widget.followUserLocation;
    _initializeLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _locationSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatusAndSubscribe();
    }
  }

  Future<void> _initializeLocation() async {
    await _checkStatusAndSubscribe();
  }

  Future<void> _checkStatusAndSubscribe() async {
    final enabled = await _locationService.isGpsEnabled();
    final perm = await _locationService.checkPermissionStatus();
    if (!mounted) return;

    setState(() {
      _isGpsEnabled = enabled;
      _permissionStatus = perm;
    });

    if (!enabled ||
        (perm != LocationPermission.whileInUse &&
            perm != LocationPermission.always)) {
      _locationSubscription?.cancel();
      _locationSubscription = null;
      return;
    }

    // Attempt immediate single fix for fast initial camera centering
    final singleFix = await _locationService.getCurrentLocation();
    if (singleFix.isSuccess &&
        singleFix.dataOrNull != null &&
        singleFix.dataOrNull!.isValid) {
      final loc = singleFix.dataOrNull!;
      if (mounted) {
        setState(() {
          _currentLocation = loc;
        });
        if (_isFollowingUser) {
          _mapController.move(
            LatLng(loc.latitude, loc.longitude),
            widget.initialZoom,
          );
        }
      }
    }

    // Subscribe to continuous real location stream
    if (mounted) _subscribeToStream();
  }

  void _subscribeToStream() {
    _locationSubscription?.cancel();
    _locationSubscription = _locationService.getLocationStream().listen(
      (point) {
        if (!mounted) return;
        setState(() {
          _currentLocation = point;
          _errorMessage = null;
        });

        if (_isFollowingUser && point.isValid) {
          _mapController.move(
            LatLng(point.latitude, point.longitude),
            _mapController.camera.zoom,
          );
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          if (error is AppError) {
            _errorMessage = error.message;
          } else {
            _errorMessage = 'Location stream error: $error';
          }
        });
      },
    );
  }

  @override
  void didUpdateWidget(covariant RealMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final points = widget.polylinePoints;
    if (points == null ||
        points.length < 2 ||
        points == oldWidget.polylinePoints ||
        widget.followUserLocation) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.all(32),
            maxZoom: 16,
          ),
        );
      }
    });
  }

  void _recenterMap() {
    final loc = _currentLocation;
    if (loc != null && loc.isValid) {
      setState(() {
        _isFollowingUser = true;
      });
      _mapController.move(
        LatLng(loc.latitude, loc.longitude),
        widget.initialZoom,
      );
    } else {
      _checkStatusAndSubscribe();
    }
  }

  void _zoomIn() {
    _mapController.move(
      _mapController.camera.center,
      (_mapController.camera.zoom + 1).clamp(3.0, 18.0),
    );
  }

  void _zoomOut() {
    _mapController.move(
      _mapController.camera.center,
      (_mapController.camera.zoom - 1).clamp(3.0, 18.0),
    );
  }

  Future<void> _requestPermission() async {
    final result = await _locationService.requestPermission();
    if (!mounted) return;
    setState(() {
      _permissionStatus = result;
    });
    if (result == LocationPermission.whileInUse ||
        result == LocationPermission.always) {
      _checkStatusAndSubscribe();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recorded = widget.polylinePoints?.isNotEmpty == true;
    final denied = ![
      LocationPermission.always,
      LocationPermission.whileInUse,
    ].contains(_permissionStatus);
    final blocked = _permissionStatus == LocationPermission.deniedForever;
    final initialCenter = recorded
        ? widget.polylinePoints!.first
        : _currentLocation != null && _currentLocation!.isValid
        ? LatLng(_currentLocation!.latitude, _currentLocation!.longitude)
        : const LatLng(22.5, 79);
    return Stack(
      children: [
        // ── Map Surface ───────────────────────────────────────────────────
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: !recorded && _currentLocation == null
                ? 4
                : widget.initialZoom,
            initialCameraFit: recorded && widget.polylinePoints!.length > 1
                ? CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints(widget.polylinePoints!),
                    padding: const EdgeInsets.all(32),
                    maxZoom: 16,
                  )
                : null,
            minZoom: 3.0,
            maxZoom: 18.0,
            onPositionChanged: (position, hasGesture) {
              if (hasGesture && _isFollowingUser) {
                setState(() {
                  _isFollowingUser = false;
                });
              }
            },
          ),
          children: [
            // Theme-Aware Map Tiles (Clean & Watermark-Free Esri Canvas Tiles)
            Builder(
              builder: (ctx) {
                final isDark = Theme.of(ctx).brightness == Brightness.dark;
                final tileUrl = isDark
                    ? MapConfig.darkTileUrl
                    : MapConfig.lightTileUrl;

                return TileLayer(
                  urlTemplate: tileUrl,
                  userAgentPackageName: 'com.ridermate.ridermate',
                  tileProvider: NetworkTileProvider(),
                  errorTileCallback: (tile, error, stackTrace) {
                    if (!_hasTileError) {
                      setState(() {
                        _hasTileError = true;
                      });
                    }
                  },
                );
              },
            ),

            // Polyline Layer for Routes
            if (widget.polylinePoints != null &&
                widget.polylinePoints!.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.polylinePoints!,
                    color: AppColors.circuitOrange,
                    strokeWidth: 5.0,
                  ),
                ],
              ),

            // Accuracy Circle Layer
            if (_currentLocation != null &&
                _currentLocation!.isValid &&
                _currentLocation!.accuracy > 0)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: LatLng(
                      _currentLocation!.latitude,
                      _currentLocation!.longitude,
                    ),
                    radius: _currentLocation!.accuracy,
                    useRadiusInMeter: true,
                    color: AppColors.circuitOrange.withValues(alpha: 0.15),
                    borderColor: AppColors.circuitOrange.withValues(alpha: 0.5),
                    borderStrokeWidth: 1.5,
                  ),
                ],
              ),

            // Additional Custom Markers (Destination or Group Members)
            if (widget.extraMarkers != null && widget.extraMarkers!.isNotEmpty)
              MarkerLayer(markers: widget.extraMarkers!),

            // Real Device Location Marker Layer
            if (_currentLocation != null && _currentLocation!.isValid)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(
                      _currentLocation!.latitude,
                      _currentLocation!.longitude,
                    ),
                    width: 50,
                    height: 50,
                    child: _buildLocationMarker(_currentLocation!),
                  ),
                ],
              ),
          ],
        ),

        // ── Tile Load / Network Warning Banner ────────────────────────────
        if (_hasTileError)
          Positioned(
            top: widget.followUserLocation ? 88 : 8,
            left: AppSpacing.marginMobile,
            right: AppSpacing.marginMobile,
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      color: Colors.amberAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Map tiles unavailable',
                        style: AppTextStyles.labelCapsSm(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        const Positioned(
          top: 3,
          right: 5,
          child: IgnorePointer(
            child: ColoredBox(
              color: Colors.black54,
              child: Text(
                ' Esri · HERE · Garmin ',
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
          ),
        ),
        // ── Custom Overlay Child (Passed by screens) ───────────────────────
        if (widget.overlayChild != null) widget.overlayChild!,

        // ── Map Floating Control Buttons (Recenter / Zoom) ─────────────────
        if (!recorded && _currentLocation == null)
          Positioned(
            left: 8,
            bottom: 6,
            child: Material(
              color: const Color(0xe61b1d20),
              borderRadius: BorderRadius.circular(24),
              child: TextButton.icon(
                icon: const Icon(
                  Icons.location_searching,
                  size: 16,
                  color: Colors.orange,
                ),
                onPressed: () {
                  if (!_isGpsEnabled) {
                    Geolocator.openLocationSettings();
                  } else if (blocked) {
                    platform.openAppSettings();
                  } else if (denied) {
                    _requestPermission();
                  } else {
                    _recenterMap();
                  }
                },
                label: Text(
                  !_isGpsEnabled
                      ? 'GPS off · Settings'
                      : denied
                      ? 'Enable location'
                      : 'Find my location',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
        if (widget.showControls)
          Positioned(
            right: AppSpacing.marginMobile,
            bottom: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.showRecenterButton && _currentLocation != null)
                  FloatingActionButton.small(
                    heroTag: null,
                    backgroundColor: _isFollowingUser
                        ? AppColors.circuitOrange
                        : AppColors.surfaceContainerHigh,
                    foregroundColor: Colors.white,
                    onPressed: _recenterMap,
                    child: Icon(
                      _isFollowingUser
                          ? Icons.my_location
                          : Icons.location_searching,
                    ),
                  ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: null,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  foregroundColor: Colors.white,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 4),
                FloatingActionButton.small(
                  heroTag: null,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  foregroundColor: Colors.white,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLocationMarker(RidePointModel point) {
    final hasHeading = point.heading > 0;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // YOU label badge
        Positioned(
          top: -18,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.circuitOrange, width: 1),
            ),
            child: const Text(
              'YOU',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        // Rotated heading arrow & pulse core
        Transform.rotate(
          angle: hasHeading
              ? (point.heading * (3.141592653589793 / 180.0))
              : 0.0,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulse glow
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.circuitOrange.withValues(alpha: 0.3),
                ),
              ),
              // Inner solid core
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.circuitOrange,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [
                    BoxShadow(color: AppColors.circuitOrange, blurRadius: 8),
                  ],
                ),
                child: hasHeading
                    ? const Icon(
                        Icons.navigation_rounded,
                        color: Colors.white,
                        size: 14,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
