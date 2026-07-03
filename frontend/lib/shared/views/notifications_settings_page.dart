import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() => _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  bool _pushNotifications = true;
  bool _emailReminders = true;
  bool _smsUpdates = false;
  bool _appointmentAlerts = true;
  bool _marketingEmails = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Notifications', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildNotificationCard(
              title: 'Primary Channels',
              children: [
                _buildSwitchTile(
                  title: 'Push Notifications',
                  subtitle: 'Receive alerts on your device in real-time',
                  value: _pushNotifications,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  title: 'Email Alerts',
                  subtitle: 'Get confirmations, receipts, and clinical summaries',
                  value: _emailReminders,
                  onChanged: (val) => setState(() => _emailReminders = val),
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  title: 'SMS Alerts',
                  subtitle: 'Receive booking updates on your registered phone number',
                  value: _smsUpdates,
                  onChanged: (val) => setState(() => _smsUpdates = val),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildNotificationCard(
              title: 'Alert Preferences',
              children: [
                _buildSwitchTile(
                  title: 'Appointment Reminders',
                  subtitle: 'Remind me of consultations 30 minutes before start',
                  value: _appointmentAlerts,
                  onChanged: (val) => setState(() => _appointmentAlerts = val),
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  title: 'Offers & Updates',
                  subtitle: 'Keep me posted on medical articles and platform discounts',
                  value: _marketingEmails,
                  onChanged: (val) => setState(() => _marketingEmails = val),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({required String title, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(
          fontSize: 11,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}
