/// Doctor search page — premium design with animated search, filters, and rich doctor cards.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';


class DoctorSearchPage extends StatefulWidget {
  final String? initialSpecialty;
  const DoctorSearchPage({super.key, this.initialSpecialty});

  @override
  State<DoctorSearchPage> createState() => _DoctorSearchPageState();
}

class _DoctorSearchPageState extends State<DoctorSearchPage>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late String _selectedSpecialty;
  String _sortBy = 'rating';
  late AnimationController _animController;

  final _specialties = [
    'All', 'General', 'Cardiology', 'Neurology', 'Dermatology',
    'Pediatrics', 'Ophthalmology', 'Orthopedics', 'ENT', 'Psychiatry',
  ];

  final _doctors = const [
    _DoctorData(
      name: 'Dr. Sarah Wilson',
      specialty: 'Cardiologist',
      hospital: 'Apollo Hospital, Mumbai',
      rating: 4.9,
      reviews: 142,
      experience: 12,
      fee: 800,
      isOnline: true,
      availableToday: true,
      initials: 'SW',
      color: Color(0xFFEF4444),
    ),
    _DoctorData(
      name: 'Dr. Rajesh Kumar',
      specialty: 'General Physician',
      hospital: 'Max Healthcare, Delhi',
      rating: 4.7,
      reviews: 98,
      experience: 8,
      fee: 500,
      isOnline: true,
      availableToday: true,
      initials: 'RK',
      color: Color(0xFF3B82F6),
    ),
    _DoctorData(
      name: 'Dr. Emily Chen',
      specialty: 'Neurologist',
      hospital: 'Fortis Hospital, Bangalore',
      rating: 4.9,
      reviews: 203,
      experience: 15,
      fee: 1200,
      isOnline: false,
      availableToday: false,
      initials: 'EC',
      color: Color(0xFF8B5CF6),
    ),
    _DoctorData(
      name: 'Dr. Ahmad Hassan',
      specialty: 'Dermatologist',
      hospital: 'Medanta, Gurugram',
      rating: 4.6,
      reviews: 76,
      experience: 6,
      fee: 600,
      isOnline: true,
      availableToday: true,
      initials: 'AH',
      color: Color(0xFF10B981),
    ),
    _DoctorData(
      name: 'Dr. Priya Sharma',
      specialty: 'Pediatrician',
      hospital: 'AIIMS, New Delhi',
      rating: 4.8,
      reviews: 167,
      experience: 10,
      fee: 700,
      isOnline: true,
      availableToday: false,
      initials: 'PS',
      color: Color(0xFFF59E0B),
    ),
    _DoctorData(
      name: 'Dr. Michael Patel',
      specialty: 'Ophthalmologist',
      hospital: 'Sankara Eye Hospital, Chennai',
      rating: 4.7,
      reviews: 89,
      experience: 9,
      fee: 900,
      isOnline: false,
      availableToday: true,
      initials: 'MP',
      color: Color(0xFF06B6D4),
    ),
    _DoctorData(
      name: 'Dr. Ananya Rao',
      specialty: 'Orthopedic Surgeon',
      hospital: 'Manipal Hospital, Bangalore',
      rating: 4.5,
      reviews: 54,
      experience: 7,
      fee: 1000,
      isOnline: true,
      availableToday: true,
      initials: 'AR',
      color: Color(0xFFEC4899),
    ),
    _DoctorData(
      name: 'Dr. Vikram Singh',
      specialty: 'ENT Specialist',
      hospital: 'Narayana Health, Kolkata',
      rating: 4.8,
      reviews: 131,
      experience: 14,
      fee: 750,
      isOnline: true,
      availableToday: false,
      initials: 'VS',
      color: Color(0xFF6366F1),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedSpecialty = widget.initialSpecialty ?? 'All';
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<_DoctorData> get _filteredDoctors {
    var list = _doctors.toList();
    if (_selectedSpecialty != 'All') {
      list = list.where((d) =>
          d.specialty.toLowerCase().contains(_selectedSpecialty.toLowerCase())).toList();
    }
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((d) =>
          d.name.toLowerCase().contains(query) ||
          d.specialty.toLowerCase().contains(query)).toList();
    }
    switch (_sortBy) {
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'price_low':
        list.sort((a, b) => a.fee.compareTo(b.fee));
      case 'price_high':
        list.sort((a, b) => b.fee.compareTo(a.fee));
      case 'experience':
        list.sort((a, b) => b.experience.compareTo(a.experience));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredDoctors;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient Header ──
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Find Your Doctor',
                          style: GoogleFonts.outfit(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Search from 500+ verified specialists',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Search Bar + Filters ──
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Search Field
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search by name or specialty...',
                          hintStyle: GoogleFonts.inter(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: AppColors.primary),
                          suffixIcon: PopupMenuButton<String>(
                            icon: const Icon(Icons.tune_rounded,
                                color: AppColors.textSecondary),
                            onSelected: (value) => setState(() => _sortBy = value),
                            itemBuilder: (_) => [
                              _buildSortItem('rating', 'Top Rated', Icons.star_rounded),
                              _buildSortItem('price_low', 'Price: Low → High', Icons.arrow_upward_rounded),
                              _buildSortItem('price_high', 'Price: High → Low', Icons.arrow_downward_rounded),
                              _buildSortItem('experience', 'Most Experienced', Icons.work_rounded),
                            ],
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Specialty Filter Chips
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _specialties.length,
                        itemBuilder: (context, index) {
                          final spec = _specialties[index];
                          final isSelected = _selectedSpecialty == spec;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedSpecialty = spec),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.25),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          )
                                        ]
                                      : [],
                                ),
                                child: Text(
                                  spec,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Results count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${filtered.length} doctors found',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.sort_rounded,
                                size: 16, color: AppColors.textTertiary),
                            const SizedBox(width: 4),
                            Text(
                              _sortLabel,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Doctor Cards ──
          if (filtered.isEmpty)
            SliverFillRemaining(
              child: _EmptySearchState(
                onClear: () => setState(() {
                  _searchController.clear();
                  _selectedSpecialty = 'All';
                }),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final doctor = filtered[index];
                    return _PremiumDoctorCard(
                      doctor: doctor,
                      index: index,
                      animController: _animController,
                      onTap: () => context.push('/patient/doctor/doc_$index'),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String get _sortLabel {
    switch (_sortBy) {
      case 'rating':
        return 'Top Rated';
      case 'price_low':
        return 'Price ↑';
      case 'price_high':
        return 'Price ↓';
      case 'experience':
        return 'Experience';
      default:
        return '';
    }
  }

  PopupMenuItem<String> _buildSortItem(
      String value, String label, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: _sortBy == value
                  ? AppColors.primary
                  : AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                color: _sortBy == value
                    ? AppColors.primary
                    : AppColors.textPrimary,
                fontWeight:
                    _sortBy == value ? FontWeight.w600 : FontWeight.normal,
              )),
        ],
      ),
    );
  }
}

// ── Data Class ──
class _DoctorData {
  final String name, specialty, hospital, initials;
  final double rating;
  final int reviews, experience, fee;
  final bool isOnline, availableToday;
  final Color color;

  const _DoctorData({
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.rating,
    required this.reviews,
    required this.experience,
    required this.fee,
    required this.isOnline,
    required this.availableToday,
    required this.initials,
    required this.color,
  });
}

// ── Premium Doctor Card ──
class _PremiumDoctorCard extends StatelessWidget {
  final _DoctorData doctor;
  final int index;
  final AnimationController animController;
  final VoidCallback onTap;

  const _PremiumDoctorCard({
    required this.doctor,
    required this.index,
    required this.animController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animController,
        curve: Interval(
          (index * 0.08).clamp(0.0, 0.6),
          ((index * 0.08) + 0.4).clamp(0.4, 1.0),
          curve: Curves.easeOutCubic,
        ),
      )),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: animController,
          curve: Interval(
            (index * 0.08).clamp(0.0, 0.6),
            ((index * 0.08) + 0.4).clamp(0.4, 1.0),
          ),
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border, width: 1),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            doctor.color.withValues(alpha: 0.15),
                            doctor.color.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: doctor.color.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          doctor.initials,
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: doctor.color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  doctor.name,
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (doctor.availableToday)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.successSurface,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Today',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            doctor.specialty,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            doctor.hospital,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Bottom info strip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      // Rating
                      const Icon(Icons.star_rounded,
                          color: AppColors.accent, size: 16),
                      const SizedBox(width: 3),
                      Text(
                        doctor.rating.toString(),
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        ' (${doctor.reviews})',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Experience
                      Icon(Icons.work_outline_rounded,
                          size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        '${doctor.experience} yrs',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      // Online badge
                      if (doctor.isOnline)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.videocam_rounded,
                                  size: 12, color: AppColors.primary),
                              const SizedBox(width: 3),
                              Text(
                                'Online',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 10),
                      // Price
                      Text(
                        '₹${doctor.fee}',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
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
    );
  }
}

// ── Empty State ──
class _EmptySearchState extends StatelessWidget {
  final VoidCallback onClear;
  const _EmptySearchState({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_off_rounded,
                  color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              'No doctors found',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters\nto find what you\'re looking for',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
