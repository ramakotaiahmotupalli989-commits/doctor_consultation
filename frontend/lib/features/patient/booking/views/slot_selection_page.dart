/// Slot selection page — premium calendar picker with morning/afternoon/evening sections.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';

import '../../../../core/router/app_router.dart';

class SlotSelectionPage extends StatefulWidget {
  final String doctorId;
  const SlotSelectionPage({super.key, required this.doctorId});

  @override
  State<SlotSelectionPage> createState() => _SlotSelectionPageState();
}

class _SlotSelectionPageState extends State<SlotSelectionPage> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;

  final _dates = List.generate(14, (i) => DateTime.now().add(Duration(days: i)));

  final _morningSlots = ['09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM'];
  final _afternoonSlots = ['02:00 PM', '02:30 PM', '03:00 PM', '03:30 PM', '04:00 PM'];
  final _eveningSlots = ['05:00 PM', '05:30 PM', '06:00 PM', '06:30 PM'];
  final _bookedSlots = {'10:00 AM', '03:00 PM', '05:30 PM', '09:30 AM'};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Select Slot',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // ── Doctor Mini Card ──
          Container(
            margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.06),
                  AppColors.primarySurface.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text('SW',
                        style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dr. Sarah Wilson',
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      Text('Cardiologist',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹800',
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                    Text('per visit',
                        style: GoogleFonts.inter(
                            fontSize: 10, color: AppColors.textTertiary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Date Picker Section ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Select Date',
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      Text(
                        DateFormat('MMMM yyyy').format(_selectedDate),
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 85,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _dates.length,
                    itemBuilder: (context, index) {
                      final date = _dates[index];
                      final isSelected = date.day == _selectedDate.day &&
                          date.month == _selectedDate.month;
                      final isToday = date.day == DateTime.now().day &&
                          date.month == DateTime.now().month;
                      final dayName = DateFormat('EEE').format(date);
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedDate = date;
                          _selectedTime = null;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 60,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? AppColors.primaryGradient
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: isSelected
                                ? null
                                : Border.all(color: AppColors.border),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                : [],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dayName,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white70
                                      : AppColors.textTertiary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${date.day}',
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              if (isToday) ...[
                                const SizedBox(height: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ── Time Slots ──
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Morning
                  _SlotSection(
                    icon: Icons.wb_sunny_rounded,
                    label: 'Morning',
                    color: const Color(0xFFF59E0B),
                    count:
                        '${_morningSlots.where((s) => !_bookedSlots.contains(s)).length} available',
                    slots: _morningSlots,
                    bookedSlots: _bookedSlots,
                    selectedTime: _selectedTime,
                    onSelect: (t) => setState(() => _selectedTime = t),
                  ),
                  const SizedBox(height: 20),

                  // Afternoon
                  _SlotSection(
                    icon: Icons.wb_cloudy_rounded,
                    label: 'Afternoon',
                    color: const Color(0xFF3B82F6),
                    count:
                        '${_afternoonSlots.where((s) => !_bookedSlots.contains(s)).length} available',
                    slots: _afternoonSlots,
                    bookedSlots: _bookedSlots,
                    selectedTime: _selectedTime,
                    onSelect: (t) => setState(() => _selectedTime = t),
                  ),
                  const SizedBox(height: 20),

                  // Evening
                  _SlotSection(
                    icon: Icons.nights_stay_rounded,
                    label: 'Evening',
                    color: const Color(0xFF8B5CF6),
                    count:
                        '${_eveningSlots.where((s) => !_bookedSlots.contains(s)).length} available',
                    slots: _eveningSlots,
                    bookedSlots: _bookedSlots,
                    selectedTime: _selectedTime,
                    onSelect: (t) => setState(() => _selectedTime = t),
                  ),
                  const SizedBox(height: 16),

                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendDot(color: AppColors.primary, label: 'Selected'),
                      const SizedBox(width: 20),
                      _LegendDot(
                          color: AppColors.surfaceVariant, label: 'Booked'),
                      const SizedBox(width: 20),
                      _LegendDot(color: Colors.white, label: 'Available'),
                    ],
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Bar ──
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
              if (_selectedTime != null) ...[
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEE, MMM d').format(_selectedDate),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        _selectedTime!,
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Expanded(
                flex: _selectedTime != null ? 2 : 1,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: _selectedTime != null
                        ? AppColors.primaryGradient
                        : null,
                    color: _selectedTime == null
                        ? AppColors.surfaceVariant
                        : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _selectedTime != null
                        ? [
                            BoxShadow(
                              color:
                                  AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: ElevatedButton(
                    onPressed: _selectedTime != null
                        ? () => context.push(AppRoutes.bookingConfirmation,
                                extra: {
                              'doctor_id': widget.doctorId,
                              'date': _selectedDate.toIso8601String(),
                              'time': _selectedTime,
                              'doctor_name': 'Dr. Sarah Wilson',
                              'specialty': 'Cardiologist',
                              'fee': '800',
                            })
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _selectedTime != null
                          ? 'Confirm Booking'
                          : 'Select a time slot',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _selectedTime != null
                            ? Colors.white
                            : AppColors.textTertiary,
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

// ── Slot Section ──
class _SlotSection extends StatelessWidget {
  final IconData icon;
  final String label, count;
  final Color color;
  final List<String> slots;
  final Set<String> bookedSlots;
  final String? selectedTime;
  final ValueChanged<String> onSelect;

  const _SlotSection({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.slots,
    required this.bookedSlots,
    required this.selectedTime,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const Spacer(),
            Text(count,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: slots.map((time) {
            final isBooked = bookedSlots.contains(time);
            final isSelected = selectedTime == time;
            return GestureDetector(
              onTap: isBooked ? null : () => onSelect(time),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isBooked
                      ? AppColors.surfaceVariant
                      : isSelected
                          ? null
                          : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isBooked
                        ? AppColors.border
                        : isSelected
                            ? Colors.transparent
                            : AppColors.border,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  time,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isBooked
                        ? AppColors.textTertiary
                        : isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                    decoration:
                        isBooked ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Legend Dot ──
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 11, color: AppColors.textTertiary)),
      ],
    );
  }
}
