/// Edit doctor profile page — form with backend API integration.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/data/doctor_repository.dart';
import '../../../auth/providers/auth_provider.dart';

final _doctorRepoProvider = Provider((_) => DoctorRepository());

class EditDoctorProfilePage extends ConsumerStatefulWidget {
  const EditDoctorProfilePage({super.key});

  @override
  ConsumerState<EditDoctorProfilePage> createState() => _EditDoctorProfilePageState();
}

class _EditDoctorProfilePageState extends ConsumerState<EditDoctorProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _specialtyCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _clinicNameCtrl = TextEditingController();
  final _clinicAddressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl.text = user?.fullName ?? '';
    _phoneCtrl.text = user?.phone ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(_doctorRepoProvider);
      await repo.updateDoctorProfile(
        specialty: _specialtyCtrl.text.trim().isEmpty ? null : _specialtyCtrl.text.trim(),
        qualification: _qualificationCtrl.text.trim().isEmpty ? null : _qualificationCtrl.text.trim(),
        experienceYears: int.tryParse(_experienceCtrl.text.trim()),
        bio: _bioCtrl.text.trim().isEmpty ? null : _bioCtrl.text.trim(),
        consultationFee: double.tryParse(_feeCtrl.text.trim()),
        clinicName: _clinicNameCtrl.text.trim().isEmpty ? null : _clinicNameCtrl.text.trim(),
        clinicAddress: _clinicAddressCtrl.text.trim().isEmpty ? null : _clinicAddressCtrl.text.trim(),
        city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
        licenseNumber: _licenseCtrl.text.trim().isEmpty ? null : _licenseCtrl.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Profile updated!'), backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')), backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _phoneCtrl, _specialtyCtrl, _qualificationCtrl,
        _experienceCtrl, _bioCtrl, _feeCtrl, _clinicNameCtrl, _clinicAddressCtrl, _cityCtrl, _licenseCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => context.pop()),
        title: Text('Edit Profile', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(radius: 50, backgroundColor: AppColors.secondarySurface,
                      child: Text(_nameCtrl.text.isNotEmpty ? _nameCtrl.text[0].toUpperCase() : 'D',
                        style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.secondary))),
                    Positioned(bottom: 0, right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(gradient: AppColors.secondaryGradient, shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                      )),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _section('Personal Information'),
              _field('Full Name', _nameCtrl, Icons.person_outlined,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              _field('Phone', _phoneCtrl, Icons.phone_outlined, keyboard: TextInputType.phone),
              const SizedBox(height: 8),
              _section('Professional Details'),
              _field('Specialty', _specialtyCtrl, Icons.medical_services_outlined, hint: 'e.g. Cardiologist'),
              _field('Qualification', _qualificationCtrl, Icons.school_outlined, hint: 'e.g. MBBS, MD'),
              _field('Experience (years)', _experienceCtrl, Icons.work_outlined, keyboard: TextInputType.number),
              _field('Consultation Fee (₹)', _feeCtrl, Icons.payments_outlined, keyboard: TextInputType.number),
              _field('License Number', _licenseCtrl, Icons.badge_outlined, hint: 'e.g. MH-123456'),
              _field('Bio', _bioCtrl, Icons.info_outline_rounded, hint: 'About you...', maxLines: 3),
              const SizedBox(height: 8),
              _section('Clinic Details'),
              _field('Clinic Name', _clinicNameCtrl, Icons.local_hospital_outlined),
              _field('Clinic Address', _clinicAddressCtrl, Icons.location_on_outlined, maxLines: 2),
              _field('City', _cityCtrl, Icons.location_city_outlined),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity, height: 52,
                child: Container(
                  decoration: BoxDecoration(gradient: AppColors.secondaryGradient, borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: _isLoading
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text('Save Changes', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
  );

  Widget _field(String label, TextEditingController ctrl, IconData icon, {
    String? hint, TextInputType? keyboard, int maxLines = 1, String? Function(String?)? validator,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    child: TextFormField(controller: ctrl, keyboardType: keyboard, maxLines: maxLines, validator: validator,
      decoration: InputDecoration(
        labelText: label, hintText: hint, prefixIcon: Icon(icon, color: AppColors.secondary),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.secondary, width: 2)),
      )),
  );
}
