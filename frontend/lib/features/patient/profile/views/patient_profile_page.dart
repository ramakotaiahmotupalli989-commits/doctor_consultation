/// Patient profile page — gradient header, stats, health info, premium menu.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

import '../../../../core/router/app_router.dart';
import '../../../auth/providers/auth_provider.dart';

class PatientProfilePage extends ConsumerWidget {
  const PatientProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final name = user?.fullName ?? 'Patient';
    final email = user?.email ?? 'patient@medibook.com';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient Profile Header ──
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    children: [
                      // Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Profile',
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit_outlined,
                                  color: Colors.white, size: 18),
                            ),
                            onPressed: () => context.push(AppRoutes.editPatientProfile),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Avatar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white30, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          child: Text(
                            initial,
                            style: GoogleFonts.outfit(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      if (user?.phone != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          user!.phone!,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    // ── Stats Row ──
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _StatItem(
                              value: '8',
                              label: 'Total',
                              icon: Icons.calendar_today_rounded,
                              color: AppColors.primary),
                          _VerticalDivider(),
                          _StatItem(
                              value: '2',
                              label: 'Active',
                              icon: Icons.pending_rounded,
                              color: AppColors.accent),
                          _VerticalDivider(),
                          _StatItem(
                              value: '6',
                              label: 'Completed',
                              icon: Icons.check_circle_rounded,
                              color: AppColors.success),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Health Information ──
                    Text('Health Information',
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _HealthRow(
                              label: 'Blood Group',
                              value: 'B+',
                              icon: Icons.water_drop_rounded,
                              color: AppColors.error),
                          const Divider(height: 16),
                          _HealthRow(
                              label: 'Height',
                              value: '175 cm',
                              icon: Icons.height_rounded,
                              color: AppColors.primary),
                          const Divider(height: 16),
                          _HealthRow(
                              label: 'Weight',
                              value: '72 kg',
                              icon: Icons.monitor_weight_outlined,
                              color: AppColors.secondary),
                          const Divider(height: 16),
                          _HealthRow(
                              label: 'Allergies',
                              value: 'Penicillin',
                              icon: Icons.warning_amber_rounded,
                              color: AppColors.accent),
                          const Divider(height: 16),
                          _HealthRow(
                              label: 'Conditions',
                              value: 'Mild Hypertension',
                              icon: Icons.favorite_rounded,
                              color: Color(0xFF8B5CF6)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Account Settings ──
                    Text('Account',
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    _PremiumMenuItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Edit Profile',
                      subtitle: 'Update name, phone, photo',
                      onTap: () => context.push(AppRoutes.editPatientProfile),
                    ),
                    _PremiumMenuItem(
                      icon: Icons.favorite_outline_rounded,
                      label: 'Health Records',
                      subtitle: 'Manage medical history',
                      onTap: () => context.push(AppRoutes.healthRecords),
                    ),
                    _PremiumMenuItem(
                      icon: Icons.history_rounded,
                      label: 'Appointment History',
                      subtitle: 'View past consultations',
                      onTap: () => context.go(AppRoutes.patientAppointments),
                    ),
                    _PremiumMenuItem(
                      icon: Icons.payment_outlined,
                      label: 'Payment Methods',
                      subtitle: 'Manage cards & UPI',
                      onTap: () => context.push(AppRoutes.paymentMethods),
                    ),
                    const SizedBox(height: 16),

                    // ── Preferences ──
                    Text('Preferences',
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    _PremiumMenuItem(
                      icon: Icons.notifications_outlined,
                      label: 'Notifications',
                      subtitle: 'Push, email, SMS settings',
                      onTap: () => context.push(AppRoutes.notificationsSettings),
                    ),
                    _PremiumMenuItem(
                      icon: Icons.language_rounded,
                      label: 'Language',
                      subtitle: 'English',
                      onTap: () {},
                    ),
                    _PremiumMenuItem(
                      icon: Icons.help_outline_rounded,
                      label: 'Help & Support',
                      subtitle: 'FAQs, contact us',
                      onTap: () => context.push(AppRoutes.helpSupport),
                    ),
                    _PremiumMenuItem(
                      icon: Icons.info_outline_rounded,
                      label: 'About MediBook',
                      subtitle: 'Terms, privacy policy',
                      onTap: () => context.push(AppRoutes.about),
                    ),
                    const SizedBox(height: 20),

                    // ── Logout ──
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ref.read(authProvider.notifier).logout();
                          context.go(AppRoutes.login);
                        },
                        icon:
                            const Icon(Icons.logout_rounded, color: AppColors.error),
                        label: Text('Logout',
                            style: GoogleFonts.inter(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.error, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // App version
                    Center(
                      child: Text(
                        'MediBook v1.0.0',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _StatItem(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.border,
    );
  }
}

class _HealthRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _HealthRow(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      ],
    );
  }
}

class _PremiumMenuItem extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final VoidCallback onTap;

  const _PremiumMenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.textSecondary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  Text(subtitle,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: AppColors.textTertiary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }
}
