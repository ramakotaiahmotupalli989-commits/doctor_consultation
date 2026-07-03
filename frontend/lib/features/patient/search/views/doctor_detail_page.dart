/// Doctor detail page — premium profile with gradient hero, reviews, working hours.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';


class DoctorDetailPage extends StatelessWidget {
  final String doctorId;
  const DoctorDetailPage({super.key, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient Hero Header ──
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_border_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share_outlined,
                      color: Colors.white, size: 18),
                ),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      // Avatar with ring
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white30, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          child: Text(
                            'SW',
                            style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Name + Verified
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Dr. Sarah Wilson',
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified,
                                color: AppColors.primary, size: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cardiologist • Apollo Hospital, Mumbai',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Online badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Available for Online Consultation',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Stats Row ──
                  Row(
                    children: [
                      _AnimatedStatCard(
                        icon: Icons.star_rounded,
                        value: '4.9',
                        label: 'Rating',
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 10),
                      _AnimatedStatCard(
                        icon: Icons.work_rounded,
                        value: '12+',
                        label: 'Years Exp.',
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _AnimatedStatCard(
                        icon: Icons.chat_bubble_rounded,
                        value: '142',
                        label: 'Reviews',
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 10),
                      _AnimatedStatCard(
                        icon: Icons.people_rounded,
                        value: '1.2K',
                        label: 'Patients',
                        color: Color(0xFF8B5CF6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── About Section ──
                  Text('About',
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Text(
                    'Dr. Sarah Wilson is a highly experienced cardiologist with over 12 years of practice in preventive cardiology and heart failure management. She completed her MBBS from Grant Medical College, Mumbai and MD in Cardiology from AIIMS, New Delhi. She is a member of the Indian Heart Foundation and regularly contributes to cardiology research journals.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Consultation Types ──
                  Text('Consultation Types',
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ConsultTypeCard(
                          icon: Icons.videocam_rounded,
                          label: 'Video Call',
                          fee: '₹800',
                          color: AppColors.primary,
                          duration: '30 min',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ConsultTypeCard(
                          icon: Icons.location_on_rounded,
                          label: 'In-Person',
                          fee: '₹1,200',
                          color: AppColors.secondary,
                          duration: '45 min',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Qualifications ──
                  Text('Qualifications & Experience',
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  _QualificationTile(
                    icon: Icons.school_rounded,
                    title: 'MBBS, MD - Cardiology',
                    subtitle: 'AIIMS, New Delhi • 2014',
                  ),
                  _QualificationTile(
                    icon: Icons.local_hospital_rounded,
                    title: 'Senior Cardiologist',
                    subtitle: 'Apollo Hospital, Mumbai • 2016 – Present',
                  ),
                  _QualificationTile(
                    icon: Icons.badge_rounded,
                    title: 'MCI Registration: MH-123456',
                    subtitle: 'Maharashtra Medical Council',
                  ),
                  _QualificationTile(
                    icon: Icons.emoji_events_rounded,
                    title: 'Best Cardiologist Award',
                    subtitle: 'Indian Heart Foundation • 2022',
                  ),
                  const SizedBox(height: 28),

                  // ── Working Hours ──
                  Text('Working Hours',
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
                        _WorkingHourRow(
                            day: 'Monday – Friday',
                            time: '09:00 AM – 05:00 PM',
                            isActive: true),
                        const Divider(height: 16),
                        _WorkingHourRow(
                            day: 'Saturday',
                            time: '09:00 AM – 01:00 PM',
                            isActive: true),
                        const Divider(height: 16),
                        _WorkingHourRow(
                            day: 'Sunday',
                            time: 'Closed',
                            isActive: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Reviews Section ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Patient Reviews',
                          style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      TextButton(
                        onPressed: () {},
                        child: Text('See All',
                            style: GoogleFonts.inter(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ReviewCard(
                    name: 'Amit Khanna',
                    initials: 'AK',
                    rating: 5.0,
                    date: '2 days ago',
                    comment:
                        'Dr. Wilson was incredibly thorough and patient. She explained my condition clearly and the treatment plan was very effective. Highly recommended!',
                    color: Color(0xFF3B82F6),
                  ),
                  _ReviewCard(
                    name: 'Priya Mehta',
                    initials: 'PM',
                    rating: 4.0,
                    date: '1 week ago',
                    comment:
                        'Good consultation experience. The video call quality was excellent and she followed up after the appointment. Would visit again.',
                    color: Color(0xFFEC4899),
                  ),
                  _ReviewCard(
                    name: 'Rahul Desai',
                    initials: 'RD',
                    rating: 5.0,
                    date: '2 weeks ago',
                    comment:
                        'Best cardiologist I\'ve consulted. Very knowledgeable and genuinely cares about her patients. The entire team at Apollo was supportive.',
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom CTA ──
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Consultation Fee',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  Text(
                    '₹800',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        context.push('/patient/doctor/$doctorId/book'),
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(
                      'Book Appointment',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat Card ──
class _AnimatedStatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;

  const _AnimatedStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Consultation Type Card ──
class _ConsultTypeCard extends StatelessWidget {
  final IconData icon;
  final String label, fee, duration;
  final Color color;

  const _ConsultTypeCard({
    required this.icon,
    required this.label,
    required this.fee,
    required this.color,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('$duration session',
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(fee,
              style: GoogleFonts.outfit(
                  fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

// ── Qualification Tile ──
class _QualificationTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _QualificationTile(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: GoogleFonts.inter(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Working Hour Row ──
class _WorkingHourRow extends StatelessWidget {
  final String day, time;
  final bool isActive;
  const _WorkingHourRow(
      {required this.day, required this.time, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(day,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
        Text(
          time,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.success : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ── Review Card ──
class _ReviewCard extends StatelessWidget {
  final String name, initials, date, comment;
  final double rating;
  final Color color;
  const _ReviewCard({
    required this.name,
    required this.initials,
    required this.rating,
    required this.date,
    required this.comment,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Text(initials,
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    Text(date,
                        style: GoogleFonts.inter(
                            fontSize: 11, color: AppColors.textTertiary)),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 14,
                    color: AppColors.accent,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
