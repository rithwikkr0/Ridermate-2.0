import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/router/app_router.dart';
import '../../safety/controllers/sos_controller.dart';
import '../../safety/utils/phone_number_utils.dart';
import 'add_emergency_contact_screen.dart';

class SafetyCenterScreen extends StatefulWidget {
  const SafetyCenterScreen({super.key});
  @override
  State<SafetyCenterScreen> createState() => _SafetyCenterScreenState();
}

class _SafetyCenterScreenState extends State<SafetyCenterScreen> {
  bool _crashDetection = true;
  bool _autoSos = true;
  bool _locationSharing = true;

  String? _statusMessage;
  bool _isSuccessStatus = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SosController>().loadContacts();
    });
  }

  void _showFeedback(String message, {required bool isSuccess}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _isSuccessStatus = isSuccess;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: isSuccess ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleSms(SosController controller) async {
    final res = await controller.dispatchSmsOnly();
    if (!mounted) return;
    if (res.isSuccess) {
      _showFeedback(res.data ?? 'SMS composer opened', isSuccess: true);
    } else {
      _showFeedback(res.error?.message ?? 'Failed to open SMS composer', isSuccess: false);
    }
  }

  Future<void> _handleWhatsApp(SosController controller) async {
    final res = await controller.dispatchWhatsAppOnly();
    if (!mounted) return;
    if (res.isSuccess) {
      _showFeedback(res.data ?? 'WhatsApp opened', isSuccess: true);
    } else {
      _showFeedback(res.error?.message ?? 'Failed to open WhatsApp', isSuccess: false);
    }
  }

  Future<void> _handleCall(SosController controller, {String? overridePhone}) async {
    final res = await controller.dispatchCallOnly(overridePhone: overridePhone);
    if (!mounted) return;
    if (res.isSuccess) {
      _showFeedback(res.data ?? 'Calling contact', isSuccess: true);
    } else {
      _showFeedback(res.error?.message ?? 'Unable to start call', isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sosController = context.watch<SosController>();
    final contacts = sosController.contacts;
    final primary = sosController.primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);
    final isActionLoading = sosController.isActionInProgress;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.3),
                radius: 1.2,
                colors: [Color(0x1AFF0000), Colors.transparent],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.marginMobile,
                AppSpacing.md,
                AppSpacing.marginMobile,
                120, // Prevents bottom nav overlap
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurface, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Safety Center', style: AppTextStyles.headlineLg(color: AppColors.onSurface)),
                    ],
                  ).animate().fadeIn(),
                  const SizedBox(height: AppSpacing.lg),

                  // Missing Emergency Contact Warning Banner
                  if (contacts.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.amber, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('⚠ No Emergency Contact Configured', style: AppTextStyles.headlineSm(color: Colors.amber)),
                                const SizedBox(height: 2),
                                Text(
                                  'Add a trusted contact to enable 1-tap SMS, WhatsApp & direct emergency calls.',
                                  style: AppTextStyles.bodyXs(color: AppColors.onSurface),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AddEditEmergencyContactScreen()),
                            ).then((_) => sosController.loadContacts()),
                            child: const Text('ADD CONTACT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: -0.1),

                  // PRIMARY TRUSTED CONTACT & 1-TAP SOS ACTIONS CARD
                  GlassCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.shield_rounded, color: AppColors.circuitOrange, size: 20),
                                const SizedBox(width: 6),
                                Text('TRUSTED EMERGENCY CONTACT', style: AppTextStyles.labelCaps(color: AppColors.circuitOrange)),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => context.push(AppRoutes.emergencyContacts),
                              child: Text(
                                contacts.isEmpty ? 'Configure' : 'Manage',
                                style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        if (primary != null) ...[
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.circuitOrange.withValues(alpha: 0.2),
                                child: Text(
                                  primary.name.isNotEmpty ? primary.name[0].toUpperCase() : '?',
                                  style: AppTextStyles.statLabel(color: AppColors.circuitOrange),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(primary.name, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'PRIMARY',
                                            style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${primary.relationship} · ${PhoneNumberUtils.formatDisplay(primary.phoneNumber)}',
                                      style: AppTextStyles.bodyXs(color: AppColors.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'No trusted contact configured. Please add one below.',
                              style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                            ),
                          ),
                        ],

                        const SizedBox(height: AppSpacing.md),
                        const Divider(height: 1, color: Color(0x1AFFFFFF)),
                        const SizedBox(height: AppSpacing.md),

                        // Required Visible Actions: [ SMS ] [ WhatsApp ] [ CALL ]
                        Row(
                          children: [
                            // 1. SMS Action
                            Expanded(
                              child: _EmergencyActionButton(
                                icon: Icons.message_rounded,
                                label: 'SMS',
                                backgroundColor: AppColors.surfaceContainerHigh,
                                foregroundColor: AppColors.onSurface,
                                isLoading: isActionLoading,
                                onPressed: isActionLoading ? null : () => _handleSms(sosController),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // 2. WhatsApp Action
                            Expanded(
                              child: _EmergencyActionButton(
                                icon: Icons.chat_rounded,
                                label: 'WhatsApp',
                                backgroundColor: const Color(0xFF25D366),
                                foregroundColor: Colors.white,
                                isLoading: isActionLoading,
                                onPressed: isActionLoading ? null : () => _handleWhatsApp(sosController),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // 3. CALL Action — Visually Obvious & High Contrast
                            Expanded(
                              flex: 1,
                              child: _EmergencyActionButton(
                                icon: Icons.phone_in_talk_rounded,
                                label: 'CALL',
                                backgroundColor: const Color(0xFFFF2222),
                                foregroundColor: Colors.white,
                                isProminent: true,
                                isLoading: isActionLoading,
                                onPressed: isActionLoading ? null : () => _handleCall(sosController),
                              ),
                            ),
                          ],
                        ),

                        // Status message badge
                        if (_statusMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _isSuccessStatus
                                  ? Colors.green.withValues(alpha: 0.15)
                                  : Colors.red.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _isSuccessStatus ? Colors.greenAccent : Colors.redAccent,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isSuccessStatus ? Icons.check_circle_outline : Icons.error_outline,
                                  size: 14,
                                  color: _isSuccessStatus ? Colors.greenAccent : Colors.redAccent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _statusMessage!,
                                    style: AppTextStyles.caption(
                                      color: _isSuccessStatus ? Colors.greenAccent : Colors.redAccent,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ).animate().fadeIn(delay: 50.ms),
                  const SizedBox(height: AppSpacing.md),

                  // Automated Countdown Trigger
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.timer_outlined, color: AppColors.circuitOrange, size: 22),
                      title: Text('Automated SOS Countdown', style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                      subtitle: Text('Start 5s countdown sequence with live tracking', style: AppTextStyles.caption(color: AppColors.onSurfaceVariant)),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant, size: 20),
                      onTap: () => context.push('/sos/countdown'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Safety Controls
                  Text('Safety Controls', style: AppTextStyles.headlineSm(color: AppColors.onSurface)),
                  const SizedBox(height: AppSpacing.sm),
                  GlassCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _ToggleTile('Crash Detection', 'Automatically detects high-impact crashes',
                            Icons.car_crash_rounded, _crashDetection, (v) => setState(() => _crashDetection = v)),
                        _divider(),
                        _ToggleTile('Auto-SOS Dispatch', 'Triggers 5s SOS countdown on crash',
                            Icons.sos_rounded, _autoSos, (v) => setState(() => _autoSos = v)),
                        _divider(),
                        _ToggleTile('Live Location Broadcast', 'Broadcasts GPS stream during active ride',
                            Icons.location_on_rounded, _locationSharing, (v) => setState(() => _locationSharing = v)),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: AppSpacing.lg),

                  // Emergency Contacts Header & Action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('All Contacts (${contacts.length})', style: AppTextStyles.headlineSm(color: AppColors.onSurface)),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.emergencyContacts),
                        child: Text('Manage', style: AppTextStyles.labelCaps(color: AppColors.circuitOrange)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GlassCard(
                    padding: EdgeInsets.zero,
                    child: contacts.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: [
                                const Icon(Icons.person_add_outlined, color: AppColors.onSurfaceVariant),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text('No emergency contacts added yet.',
                                      style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: contacts.take(3).map((contact) {
                              final isPrimary = contact.id == primary?.id;
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: isPrimary
                                              ? AppColors.circuitOrange.withValues(alpha: 0.2)
                                              : AppColors.surfaceContainerHigh,
                                          child: Text(
                                            contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                                            style: AppTextStyles.statLabel(
                                              color: isPrimary ? AppColors.circuitOrange : AppColors.onSurface,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(contact.name, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                                                  if (isPrimary) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: Colors.amber.withValues(alpha: 0.2),
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                      child: const Text('PRIMARY', style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              Text('${contact.relationship} · ${PhoneNumberUtils.formatDisplay(contact.phoneNumber)}',
                                                  style: AppTextStyles.bodyXs(color: AppColors.onSurfaceVariant)),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.phone, color: Colors.greenAccent, size: 20),
                                          onPressed: () => _handleCall(sosController, overridePhone: contact.phoneNumber),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (contact != contacts.take(3).last) _divider(),
                                ],
                              );
                            }).toList(),
                          ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: AppSpacing.lg),

                  // History Navigation
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () => context.push(AppRoutes.safetyHistory),
                          child: Column(
                            children: [
                              const Icon(Icons.history_rounded, color: AppColors.circuitOrange, size: 28),
                              const SizedBox(height: 8),
                              Text('Safety & SOS History', style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 300.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0x1AFFFFFF));
}

/// High-visibility emergency action button widget.
class _EmergencyActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isProminent;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _EmergencyActionButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.isProminent = false,
    this.isLoading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isProminent
                ? const BorderSide(color: Colors.white70, width: 1.5)
                : BorderSide.none,
          ),
          elevation: isProminent ? 4 : 1,
        ),
        onPressed: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: isProminent ? 22 : 18, color: foregroundColor),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: foregroundColor,
                fontSize: isProminent ? 12 : 11,
                fontWeight: isProminent ? FontWeight.w900 : FontWeight.bold,
                letterSpacing: isProminent ? 0.8 : 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile(this.title, this.subtitle, this.icon, this.value, this.onChanged);
  final String title, subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.circuitOrange, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                  Text(subtitle, style: AppTextStyles.bodyXs(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged, activeThumbColor: AppColors.circuitOrange),
          ],
        ),
      );
}
