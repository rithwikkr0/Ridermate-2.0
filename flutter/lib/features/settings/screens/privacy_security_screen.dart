import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/database_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/sqlite_auth_service.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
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
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.settings);
                          }
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Privacy & Security', style: AppTextStyles.headlineMd()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Privacy', style: AppTextStyles.headlineSm()),
                  const SizedBox(height: AppSpacing.md),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildStatusTile('Public Profile', 'Local only — not published'),
                        _buildStatusTile('Share Rides Publicly', 'Off — rides stay on this device'),
                        _buildStatusTile('Location Visibility', 'Not shared with remote servers'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Security', style: AppTextStyles.headlineSm()),
                  const SizedBox(height: AppSpacing.md),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildArrowTile(context, 'Change Password'),
                        _buildArrowTile(context, 'Two-Factor Authentication'),
                        _buildArrowTile(context, 'Active Sessions'),
                        ListTile(
                          title: const Text('Account Deletion & Sign Out', style: TextStyle(color: Colors.red, fontFamily: 'Inter')),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppColors.surfaceContainerHigh,
                                title: const Text('Delete Account?', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                content: Text(
                                  'Deleting your local account permanently erases rides, garage records, memories, and contacts stored on this device for this account. Cloud deletion uses DELETE /api/v1/auth/me when connected.',
                                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: Text('Cancel', style: AppTextStyles.button(color: AppColors.onSurface)),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.of(ctx).pop();
                                      await context.read<AuthController>().logout();
                                      if (context.mounted) context.go(AppRoutes.login);
                                    },
                                    child: const Text('Sign Out Only'),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    onPressed: () async {
                                      final auth = context.read<AuthController>();
                                      final uid = auth.currentUser?.id ?? '';
                                      Navigator.of(ctx).pop();
                                      final res = await SqliteAuthService(DatabaseService.instance).deleteLocalAccount(uid);
                                      if (!context.mounted) return;
                                      if (res.isSuccess) {
                                        await auth.logout();
                                        if (context.mounted) context.go(AppRoutes.login);
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(res.error?.message ?? 'Account deletion failed')),
                                        );
                                      }
                                    },
                                    child: const Text('Delete Local Data', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );
                          },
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
    );
  }

  Widget _buildStatusTile(String title, String subtitle) {
    return ListTile(
      title: Text(title, style: AppTextStyles.bodyMd()),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.lock_outline, color: AppColors.onSurfaceVariant, size: 18),
    );
  }

  Widget _buildArrowTile(BuildContext context, String title) {
    return ListTile(
      title: Text(title, style: AppTextStyles.bodyMd()),
      trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      onTap: () {
        if (title.toLowerCase().contains('password')) {
          context.push(AppRoutes.resetPassword);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title is unavailable in local-only mode.'),
              backgroundColor: AppColors.surfaceContainerHigh,
            ),
          );
        }
      },
    );
  }
}
