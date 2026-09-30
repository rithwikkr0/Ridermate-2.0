import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// RiderMate 2.0 — Resilient Universal Image Helper
/// Supports:
/// 1. Local Flutter Assets (`assets/...`)
/// 2. Remote Network Images (`https://...` or `http://...`)
/// 3. Device Storage Files (`/data/...` or `C:\...`)
/// 4. Graceful offline asset fallback
Widget buildUniversalRideImage(
  String path, {
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
  String fallbackAsset = 'assets/images/onboard_squad.jpg',
  Widget? customFallback,
}) {
  final fallback = customFallback ??
      Image.asset(
        fallbackAsset,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (ctx, err, stack) => Container(
          width: width,
          height: height,
          color: AppColors.surfaceContainerHigh,
          child: const Center(
            child: Icon(Icons.directions_bike, color: AppColors.circuitOrange, size: 36),
          ),
        ),
      );

  if (path.isEmpty) return fallback;

  if (path.startsWith('assets/')) {
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (ctx, err, stack) => fallback,
    );
  }

  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (ctx, err, stack) => fallback,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppColors.surfaceContainerHigh,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.circuitOrange,
              ),
            ),
          ),
        );
      },
    );
  }

  // Device File
  return Image.file(
    File(path),
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (ctx, err, stack) => fallback,
  );
}
