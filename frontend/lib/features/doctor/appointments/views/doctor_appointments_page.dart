/// Doctor appointments page — premium tabs with count badges and rich patient cards.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';


class DoctorAppointmentsPage extends StatefulWidget {
  const DoctorAppointmentsPage({super.key});

  @override
  State<DoctorAppointmentsPage> createState() =>
      _DoctorAppointmentsPageState();
}

class _DoctorAppointmentsPageState extends State<DoctorAppointmentsPage>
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
        title: Text('Appointments',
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
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle:
                  GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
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
                        const Text('Pending'),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('3',
                              style: GoogleFonts.inter(fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                ),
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
                          child: Text('4',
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
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PendingList(),
          _UpcomingList(),
          _PastList(),
        ],
      ),
    );
  }
}

// ── Pending ──
class _PendingList extends StatelessWidget {
  final _patients = const [
    _PatientData(
        name: 'John Smith',
        age: 34,
        initials: 'JS',
        time: 'Today, 10:00 AM',
        type: 'Video Call',
        reason: 'Chest pain and shortness of breath',
        color: Color(0xFF3B82F6)),
    _PatientData(
        name: 'Emma Davis',
        age: 28,
        initials: 'ED',
        time: 'Today, 11:30 AM',
        type: 'In-Person',
        reason: 'Follow-up on blood pressure medication',
        color: Color(0xFFEC4899)),
    _PatientData(
        name: 'Vikram Patel',
        age: 52,
        initials: 'VP',
        time: 'Tomorrow, 09:00 AM',
        type: 'Video Call',
        reason: 'Heart palpitations, need ECG review',
        color: Color(0xFF10B981)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _patients.length,
      itemBuilder: (context, index) {
        final p = _patients[index];
        return GestureDetector(
          onTap: () {
            context.push(
              AppRoutes.doctorAppointmentDetail,
              extra: {
                'name': p.name,
                'initials': p.initials,
                'age': p.age,
                'time': p.time,
                'type': p.type,
                'reason': p.reason,
                'status': 'Pending',
                'color': p.color,
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.2), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          p.color.withValues(alpha: 0.15),
                          p.color.withValues(alpha: 0.05),
                        ]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(p.initials,
                            style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: p.color)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.name,
                                  style: GoogleFonts.outfit(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text('${p.age}y',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.textTertiary)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                p.type == 'Video Call'
                                    ? Icons.videocam_rounded
                                    : Icons.location_on_rounded,
                                size: 13,
                                color: AppColors.textTertiary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${p.type} • ${p.time}',
                                  style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('New',
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Reason
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.description_outlined,
                          size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(p.reason,
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side:
                              const BorderSide(color: AppColors.error, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Reject',
                            style: GoogleFonts.inter(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.secondaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text('Accept',
                              style: GoogleFonts.inter(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Upcoming ──
class _UpcomingList extends StatelessWidget {
  final _patients = const [
    _PatientData(
        name: 'Alice Brown',
        age: 45,
        initials: 'AB',
        time: 'Jun 28, 09:00 AM',
        type: 'Video Call',
        reason: 'Annual heart checkup',
        color: Color(0xFF6366F1)),
    _PatientData(
        name: 'Raj Kumar',
        age: 38,
        initials: 'RK',
        time: 'Jun 28, 10:30 AM',
        type: 'In-Person',
        reason: 'Hypertension follow-up',
        color: Color(0xFFF59E0B)),
    _PatientData(
        name: 'Sarah Lee',
        age: 29,
        initials: 'SL',
        time: 'Jun 29, 02:00 PM',
        type: 'Video Call',
        reason: 'Irregular heartbeat consultation',
        color: Color(0xFFEF4444)),
    _PatientData(
        name: 'Anita Desai',
        age: 56,
        initials: 'AD',
        time: 'Jun 30, 11:00 AM',
        type: 'In-Person',
        reason: 'Post-surgery review',
        color: Color(0xFF06B6D4)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _patients.length,
      itemBuilder: (context, index) {
        final p = _patients[index];
        return GestureDetector(
          onTap: () {
            context.push(
              AppRoutes.doctorAppointmentDetail,
              extra: {
                'name': p.name,
                'initials': p.initials,
                'age': p.age,
                'time': p.time,
                'type': p.type,
                'reason': p.reason,
                'status': 'Confirmed',
                'color': p.color,
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      p.color.withValues(alpha: 0.15),
                      p.color.withValues(alpha: 0.05),
                    ]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(p.initials,
                        style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: p.color)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              p.name,
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('${p.age}y',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textTertiary)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              p.time,
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.secondaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_rounded, size: 16),
                        const SizedBox(width: 4),
                        Text('Start',
                            style: GoogleFonts.inter(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Past ──
class _PastList extends StatelessWidget {
  final _patients = const [
    _PatientData(
        name: 'Meera Nair',
        age: 42,
        initials: 'MN',
        time: 'Jun 25, 2026',
        type: 'Video Call',
        reason: '',
        color: Color(0xFF8B5CF6)),
    _PatientData(
        name: 'David Chen',
        age: 55,
        initials: 'DC',
        time: 'Jun 24, 2026',
        type: 'In-Person',
        reason: '',
        color: Color(0xFF3B82F6)),
    _PatientData(
        name: 'Priya Gupta',
        age: 31,
        initials: 'PG',
        time: 'Jun 22, 2026',
        type: 'Video Call',
        reason: '',
        color: Color(0xFF10B981)),
    _PatientData(
        name: 'Arjun Reddy',
        age: 48,
        initials: 'AR',
        time: 'Jun 20, 2026',
        type: 'In-Person',
        reason: '',
        color: Color(0xFFF59E0B)),
    _PatientData(
        name: 'Lisa Wong',
        age: 36,
        initials: 'LW',
        time: 'Jun 18, 2026',
        type: 'Video Call',
        reason: '',
        color: Color(0xFFEC4899)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _patients.length,
      itemBuilder: (context, index) {
        final p = _patients[index];
        return GestureDetector(
          onTap: () {
            context.push(
              AppRoutes.doctorAppointmentDetail,
              extra: {
                'name': p.name,
                'initials': p.initials,
                'age': p.age,
                'time': p.time,
                'type': p.type,
                'reason': p.reason.isEmpty
                    ? 'Routine post-treatment cardiology follow-up session.'
                    : p.reason,
                'status': 'Completed',
                'color': p.color,
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: p.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(p.initials,
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: p.color)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              p.name,
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('${p.age}y',
                              style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textTertiary)),
                        ],
                      ),
                      Text(
                        p.time,
                        style: GoogleFonts.inter(
                            fontSize: 12, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 14),
                      const SizedBox(width: 4),
                      Text('Done',
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PatientData {
  final String name, initials, time, type, reason;
  final int age;
  final Color color;
  const _PatientData({
    required this.name,
    required this.age,
    required this.initials,
    required this.time,
    required this.type,
    required this.reason,
    required this.color,
  });
}
