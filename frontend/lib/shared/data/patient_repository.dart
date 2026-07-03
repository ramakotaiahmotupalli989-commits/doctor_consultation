/// Patient repository — API calls for patient profile management.
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/doctor_model.dart';

class PatientRepository {
  final Dio _dio = ApiClient().dio;

  /// Get patient's full profile (user + health info).
  Future<Map<String, dynamic>> getPatientProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.patientProfile);
      return response.data['data'] as Map<String, dynamic>;
    } catch (_) {
      return _mockPatientProfile();
    }
  }

  /// Update patient health profile.
  Future<PatientProfileModel> updatePatientProfile({
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? allergies,
    String? medicalConditions,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) async {
    final body = <String, dynamic>{};
    if (dateOfBirth != null) body['date_of_birth'] = dateOfBirth;
    if (gender != null) body['gender'] = gender;
    if (bloodGroup != null) body['blood_group'] = bloodGroup;
    if (allergies != null) body['allergies'] = allergies;
    if (medicalConditions != null) body['medical_conditions'] = medicalConditions;
    if (emergencyContactName != null) body['emergency_contact_name'] = emergencyContactName;
    if (emergencyContactPhone != null) body['emergency_contact_phone'] = emergencyContactPhone;

    try {
      final response = await _dio.put(ApiEndpoints.patientProfile, data: body);
      final data = response.data['data'];
      final profileData = data['profile'] as Map<String, dynamic>?;
      if (profileData != null) {
        return PatientProfileModel.fromJson(profileData);
      }
      throw Exception('No profile data returned');
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to update profile');
    }
  }

  /// Update basic user info (name, phone, avatar).
  Future<void> updateUserInfo({
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (avatarUrl != null) body['avatar_url'] = avatarUrl;

    try {
      await _dio.put(ApiEndpoints.updateUser, data: body);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to update user info');
    }
  }

  Map<String, dynamic> _mockPatientProfile() => {
    'user': {
      'id': 'mock_pat_1',
      'email': 'patient@medibook.com',
      'full_name': 'Jane Doe',
      'role': 'patient',
      'phone': '+91 99999 88888',
      'avatar_url': null,
      'is_active': true,
      'is_blocked': false,
      'is_verified': true,
      'created_at': DateTime.now().toIso8601String(),
    },
    'profile': {
      'id': 'pp_1',
      'user_id': 'mock_pat_1',
      'date_of_birth': '1995-06-15',
      'gender': 'female',
      'blood_group': 'B+',
      'allergies': 'Penicillin',
      'medical_conditions': 'Mild Hypertension',
      'emergency_contact_name': 'John Doe',
      'emergency_contact_phone': '+91 99999 77777',
    },
  };
}
