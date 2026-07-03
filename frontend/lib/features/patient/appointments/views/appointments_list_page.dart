/// Appointments list page — premium tabs with rich cards and empty states.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';


class AppointmentsListPage extends StatefulWidget {
  const AppointmentsListPage({super.key});

  @override
  State<AppointmentsListPage> createState() => _AppointmentsListPageState();
}

class _AppointmentsListPageState extends State<AppointmentsListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('My Appointments',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle:
                  GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
              padding: const EdgeInsets.all(4),
              tabs: [
                Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Upcoming'),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('2',
                              style: GoogleFonts.inter(fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                ),
                const Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Past'),
                  ),
                ),
                const Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Cancelled'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _UpcomingList(),
          _PastList(),
          _CancelledList(),
        ],
      ),
    );
  }
}

// ── Upcoming ──
class _UpcomingList extends StatelessWidget {
  final _appointments = const [
    _AppointmentData(
      doctorName: 'Dr. Sarah Wilson',
      specialty: 'Cardiologist',
      initials: 'SW',
      date: 'Today, Jun 27',
      time: '10:30 AM',
      type: 'Video Call',
      status: 'Confirmed',
      statusColor: AppColors.primary,
      color: Color(0xFFEF4444),
      fee: '₹800',
    ),
    _AppointmentData(
      doctorName: 'Dr. Rajesh Kumar',
      specialty: 'General Physician',
      initials: 'RK',
      date: 'Sat, Jun 28',
      time: '02:00 PM',
      type: 'In-Person',
      status: 'Pending',
      statusColor: AppColors.accent,
      color: Color(0xFF3B82F6),
      fee: '₹500',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final appt = _appointments[index];
        return _PremiumAppointmentCard(
          appt: appt,
          isUpcoming: true,
          onTap: () => context.push('/patient/appointment/appt_$index'),
        );
      },
    );
  }
}

// ── Past ──
class _PastList extends StatelessWidget {
  final _appointments = const [
    _AppointmentData(
      doctorName: 'Dr. Emily Chen',
      specialty: 'Neurologist',
      initials: 'EC',
      date: 'Jun 20, 2026',
      time: '11:00 AM',
      type: 'Video Call',
      status: 'Completed',
      statusColor: AppColors.success,
      color: Color(0xFF8B5CF6),
      fee: '₹1,200',
    ),
    _AppointmentData(
      doctorName: 'Dr. Priya Sharma',
      specialty: 'Pediatrician',
      initials: 'PS',
      date: 'Jun 15, 2026',
      time: '09:30 AM',
      type: 'In-Person',
      status: 'Completed',
      statusColor: AppColors.success,
      color: Color(0xFFF59E0B),
      fee: '₹700',
    ),
    _AppointmentData(
      doctorName: 'Dr. Ahmad Hassan',
      specialty: 'Dermatologist',
      initials: 'AH',
      date: 'Jun 10, 2026',
      time: '03:00 PM',
      type: 'Video Call',
      status: 'Completed',
      statusColor: AppColors.success,
      color: Color(0xFF10B981),
      fee: '₹600',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final appt = _appointments[index];
        return _PremiumAppointmentCard(
          appt: appt,
          isUpcoming: false,
          onTap: () => context.push('/patient/appointment/appt_past_$index'),
        );
      },
    );
  }
}

// ── Cancelled ──
class _CancelledList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _PremiumAppointmentCard(
          appt: const _AppointmentData(
            doctorName: 'Dr. Michael Patel',
            specialty: 'Ophthalmologist',
            initials: 'MP',
            date: 'Jun 5, 2026',
            time: '04:00 PM',
            type: 'Video Call',
            status: 'Cancelled',
            statusColor: AppColors.error,
            color: Color(0xFF06B6D4),
            fee: '₹900',
          ),
          isUpcoming: false,
          onTap: () {},
        ),
      ],
    );
  }
}

// ── Data Class ──
class _AppointmentData {
  final String doctorName, specialty, initials, date, time, type, status, fee;
  final Color statusColor, color;

  const _AppointmentData({
    required this.doctorName,
    required this.specialty,
    required this.initials,
    required this.date,
    required this.time,
    required this.type,
    required this.status,
    required this.statusColor,
    required this.color,
    required this.fee,
  });
}

// ── Premium Appointment Card ──
class _PremiumAppointmentCard extends StatelessWidget {
  final _AppointmentData appt;
  final bool isUpcoming;
  final VoidCallback onTap;

  const _PremiumAppointmentCard({
    required this.appt,
    required this.isUpcoming,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUpcoming
                ? appt.statusColor.withValues(alpha: 0.2)
                : AppColors.border,
            width: isUpcoming ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Doctor avatar
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        appt.color.withValues(alpha: 0.15),
                        appt.color.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      appt.initials,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: appt.color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appt.doctorName,
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(appt.specialty,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: appt.statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    appt.status,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: appt.statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: AppColors.textTertiary),
                    const SizedBox(width: 6),
                    Text(appt.date,
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time_rounded,
                        size: 14, color: AppColors.textTertiary),
                    const SizedBox(width: 6),
                    Text(appt.time,
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    Icon(
                      appt.type == 'Video Call'
                          ? Icons.videocam_rounded
                          : Icons.location_on_rounded,
                      size: 14,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(appt.type,
                        style: GoogleFonts.inter(
                            fontSize: 11, color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ),
            if (isUpcoming && appt.status == 'Confirmed') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: const Text('Reschedule'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.inter(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.videocam_rounded, size: 16),
                        label: const Text('Join Call'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: GoogleFonts.inter(
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
