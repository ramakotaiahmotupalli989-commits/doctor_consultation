/// Edit patient profile page — form with backend API integration.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/data/patient_repository.dart';
import '../../../auth/providers/auth_provider.dart';

final _patientRepoProvider = Provider((_) => PatientRepository());

class EditPatientProfilePage extends ConsumerStatefulWidget {
  const EditPatientProfilePage({super.key});

  @override
  ConsumerState<EditPatientProfilePage> createState() => _EditPatientProfilePageState();
}

class _EditPatientProfilePageState extends ConsumerState<EditPatientProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _emergencyNameCtrl = TextEditingController();
  final _emergencyPhoneCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();
  final _conditionsCtrl = TextEditingController();

  String? _selectedGender;
  String? _selectedBloodGroup;
  bool _isLoading = false;
  bool _isFetching = true;

  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _genders = ['male', 'female', 'other'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = ref.read(authProvider).user;
      _nameCtrl.text = user?.fullName ?? '';
      _phoneCtrl.text = user?.phone ?? '';

      final repo = ref.read(_patientRepoProvider);
      final data = await repo.getPatientProfile();
      final profile = data['profile'] as Map<String, dynamic>?;
      if (profile != null) {
        _dobCtrl.text = profile['date_of_birth']?.toString() ?? '';
        _selectedGender = profile['gender'] as String?;
        _selectedBloodGroup = profile['blood_group'] as String?;
        _allergiesCtrl.text = profile['allergies']?.toString() ?? '';
        _conditionsCtrl.text = profile['medical_conditions']?.toString() ?? '';
        _emergencyNameCtrl.text = profile['emergency_contact_name']?.toString() ?? '';
        _emergencyPhoneCtrl.text = profile['emergency_contact_phone']?.toString() ?? '';
      }
    } catch (_) {}
    if (mounted) setState(() => _isFetching = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(_patientRepoProvider);

      // Update user info
      await repo.updateUserInfo(
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      );

      // Update health profile
      await repo.updatePatientProfile(
        dateOfBirth: _dobCtrl.text.trim().isEmpty ? null : _dobCtrl.text.trim(),
        gender: _selectedGender,
        bloodGroup: _selectedBloodGroup,
        allergies: _allergiesCtrl.text.trim().isEmpty ? null : _allergiesCtrl.text.trim(),
        medicalConditions: _conditionsCtrl.text.trim().isEmpty ? null : _conditionsCtrl.text.trim(),
        emergencyContactName: _emergencyNameCtrl.text.trim().isEmpty ? null : _emergencyNameCtrl.text.trim(),
        emergencyContactPhone: _emergencyPhoneCtrl.text.trim().isEmpty ? null : _emergencyPhoneCtrl.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _dobCtrl.dispose();
    _emergencyNameCtrl.dispose(); _emergencyPhoneCtrl.dispose();
    _allergiesCtrl.dispose(); _conditionsCtrl.dispose();
    super.dispose();
  }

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
        title: Text('Edit Profile',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.primarySurface,
                            child: Text(
                              _nameCtrl.text.isNotEmpty ? _nameCtrl.text[0].toUpperCase() : 'P',
                              style: GoogleFonts.outfit(
                                  fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    _sectionTitle('Personal Information'),
                    const SizedBox(height: 12),
                    _buildField('Full Name', _nameCtrl, Icons.person_outlined, validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Name is required' : null),
                    _buildField('Phone', _phoneCtrl, Icons.phone_outlined, keyboardType: TextInputType.phone),
                    _buildField('Date of Birth', _dobCtrl, Icons.cake_outlined,
                        hint: 'YYYY-MM-DD', keyboardType: TextInputType.datetime),

                    // Gender
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: DropdownButtonFormField<String>(
                        value: _selectedGender,
                        decoration: _inputDecor('Gender', Icons.wc_outlined),
                        items: _genders.map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g[0].toUpperCase() + g.substring(1)),
                        )).toList(),
                        onChanged: (v) => setState(() => _selectedGender = v),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Health Information'),
                    const SizedBox(height: 12),

                    // Blood Group
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: DropdownButtonFormField<String>(
                        value: _selectedBloodGroup,
                        decoration: _inputDecor('Blood Group', Icons.water_drop_outlined),
                        items: _bloodGroups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setState(() => _selectedBloodGroup = v),
                      ),
                    ),
                    _buildField('Allergies', _allergiesCtrl, Icons.warning_amber_rounded,
                        hint: 'e.g. Penicillin, Peanuts'),
                    _buildField('Medical Conditions', _conditionsCtrl, Icons.favorite_outline_rounded,
                        hint: 'e.g. Diabetes, Hypertension', maxLines: 2),
                    const SizedBox(height: 16),

                    _sectionTitle('Emergency Contact'),
                    const SizedBox(height: 12),
                    _buildField('Contact Name', _emergencyNameCtrl, Icons.person_outline_rounded),
                    _buildField('Contact Phone', _emergencyPhoneCtrl, Icons.phone_outlined,
                        keyboardType: TextInputType.phone),
                    const SizedBox(height: 28),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 22, height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : Text('Save Changes',
                                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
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

  Widget _sectionTitle(String text) => Text(text,
      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary));

  Widget _buildField(String label, TextEditingController ctrl, IconData icon, {
    String? hint, TextInputType? keyboardType, int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: _inputDecor(label, icon, hint: hint),
      ),
    );
  }

  InputDecoration _inputDecor(String label, IconData icon, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.primary),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
  );
}
