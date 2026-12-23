import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/router/app_router.dart';
import '../../auth/controllers/auth_controller.dart';
import '../services/invitation_service.dart';
import '../controllers/community_controller.dart';

/// Screen displayed when opening /join?ref=... or /invite?ref=...
class InviteLandingScreen extends StatefulWidget {
  final String referralCode;

  const InviteLandingScreen({super.key, required this.referralCode});

  @override
  State<InviteLandingScreen> createState() => _InviteLandingScreenState();
}

class _InviteLandingScreenState extends State<InviteLandingScreen> {
  final InvitationService _invitationService = InvitationService();
  Map<String, dynamic>? _inviter;
  bool _isLoading = true;
  String? _error;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _loadInviter();
  }

  Future<void> _loadInviter() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final res = await _invitationService.resolveInvite(widget.referralCode);
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.isSuccess && res.dataOrNull != null) {
          _inviter = res.dataOrNull;
        } else {
          _error = res.error?.message ?? 'Could not resolve invite code';
        }
      });
    }
  }

  Future<void> _handleConnectExisting(String currentUserId) async {
    setState(() => _isConnecting = true);

    final res = await _invitationService.redeemInvite(
      inviteCode: widget.referralCode,
      newUserId: currentUserId,
    );

    if (!mounted) return;
    setState(() => _isConnecting = false);

    if (res.isSuccess) {
      // Refresh community controller state
      await context.read<CommunityController>().loadFriends();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected with ${_inviter?['full_name'] ?? 'your friend'}!'),
          backgroundColor: Colors.green,
        ),
      );
      context.go(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.error?.message ?? 'Connection failed'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final currentUser = auth.currentUser;
    final isLoggedIn = (currentUser != null);

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text('Squad Invitation', style: AppTextStyles.headlineSm(color: AppColors.onSurface)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.circuitOrange))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.marginMobile),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppSpacing.md),

                  // Header Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.circuitOrange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.circuitOrange.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      'CODE: ${widget.referralCode.toUpperCase()}',
                      style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  if (_error != null) ...[
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.amber),
                          const SizedBox(height: AppSpacing.sm),
                          Text('Invite Code Notice', style: AppTextStyles.headlineSm()),
                          const SizedBox(height: AppSpacing.xs),
                          Text(_error!, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant), textAlign: TextAlign.center),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Go to Home',
                            onPressed: () => context.go(AppRoutes.home),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_inviter != null) ...[
                    // Inviter Profile Card
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 46,
                            backgroundColor: AppColors.surfaceContainerHigh,
                            backgroundImage: (_inviter!['photo_url'] as String).isNotEmpty
                                ? NetworkImage(_inviter!['photo_url'] as String)
                                : null,
                            child: (_inviter!['photo_url'] as String).isEmpty
                                ? const Icon(Icons.person, size: 46, color: AppColors.onSurface)
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(_inviter!['full_name'] as String, style: AppTextStyles.headlineMd()),
                          Text('@${_inviter!['username']}', style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant)),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.circuitOrange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _inviter!['rider_level'] as String,
                              style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _inviter!['bio'] as String,
                            style: AppTextStyles.bodyMd(color: AppColors.onSurface),
                            textAlign: TextAlign.center,
                          ),
                          const Divider(color: AppColors.glassBorder, height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text('DISTANCE', style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${(_inviter!['distance_km'] as double).toStringAsFixed(0)} KM',
                                    style: AppTextStyles.headlineSm(color: AppColors.circuitOrange),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text('RIDES', style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_inviter!['total_rides']}',
                                    style: AppTextStyles.headlineSm(color: AppColors.circuitOrange),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      '${_inviter!['full_name']} wants to connect and ride with you on RiderMate 2.0!',
                      style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Action Buttons
                    if (isLoggedIn) ...[
                      if (currentUser.id == _inviter!['inviter_id'])
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            'This is your own invite code. Share it with your friends!',
                            style: AppTextStyles.bodyMd(color: AppColors.circuitOrange),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        PrimaryButton(
                          label: _isConnecting
                              ? 'Connecting...'
                              : 'Connect with ${_inviter!['full_name']}',
                          enabled: !_isConnecting,
                          onPressed: () => _handleConnectExisting(currentUser.id),
                        ),
                    ] else ...[
                      PrimaryButton(
                        label: 'Join RiderMate & Connect',
                        onPressed: () {
                          context.go('${AppRoutes.register}?ref=${widget.referralCode}');
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.login),
                        child: const Text('Already have an account? Log In', style: TextStyle(color: AppColors.circuitOrange)),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }
}
