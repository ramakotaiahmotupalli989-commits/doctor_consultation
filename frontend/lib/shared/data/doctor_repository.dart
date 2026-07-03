/// Doctor repository — API calls for doctor search, detail, reviews, profile updates.
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/doctor_model.dart';

class DoctorRepository {
  final Dio _dio = ApiClient().dio;

  /// Search doctors with optional filters.
  Future<List<DoctorFullModel>> searchDoctors({
    String? query,
    String? specialty,
    String? city,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (query != null && query.isNotEmpty) params['query'] = query;
      if (specialty != null && specialty != 'All') params['specialty'] = specialty;
      if (city != null) params['city'] = city;

      final response = await _dio.get(
        ApiEndpoints.doctors,
        queryParameters: params,
      );
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => DoctorFullModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return _mockDoctors(specialty);
    }
  }

  /// Get a single doctor's full profile.
  Future<DoctorFullModel> getDoctorDetail(String doctorId) async {
    try {
      final response = await _dio.get(ApiEndpoints.doctorDetail(doctorId));
      return DoctorFullModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (_) {
      return _mockDoctors(null).first;
    }
  }

  /// Get reviews for a doctor.
  Future<List<ReviewModel>> getDoctorReviews(String doctorId, {int page = 1}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.doctorReviews(doctorId),
        queryParameters: {'page': page, 'per_page': 50},
      );
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return _mockReviews();
    }
  }

  /// Update doctor profile (authenticated doctor).
  Future<DoctorProfileModel> updateDoctorProfile({
    String? specialty,
    String? qualification,
    int? experienceYears,
    String? bio,
    double? consultationFee,
    String? clinicName,
    String? clinicAddress,
    String? city,
    String? gender,
    String? licenseNumber,
  }) async {
    final body = <String, dynamic>{};
    if (specialty != null) body['specialty'] = specialty;
    if (qualification != null) body['qualification'] = qualification;
    if (experienceYears != null) body['experience_years'] = experienceYears;
    if (bio != null) body['bio'] = bio;
    if (consultationFee != null) body['consultation_fee'] = consultationFee;
    if (clinicName != null) body['clinic_name'] = clinicName;
    if (clinicAddress != null) body['clinic_address'] = clinicAddress;
    if (city != null) body['city'] = city;
    if (gender != null) body['gender'] = gender;
    if (licenseNumber != null) body['license_number'] = licenseNumber;

    try {
      final response = await _dio.put(ApiEndpoints.doctorProfile, data: body);
      return DoctorProfileModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to update profile');
    }
  }

  /// Submit a review (patient only).
  Future<void> submitReview({
    required String appointmentId,
    required double rating,
    String? comment,
  }) async {
    try {
      await _dio.post(ApiEndpoints.reviews, data: {
        'appointment_id': appointmentId,
        'rating': rating,
        if (comment != null) 'comment': comment,
      });
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to submit review');
    }
  }

  List<DoctorFullModel> _mockDoctors(String? specialty) {
    final doctors = [
      DoctorFullModel(
        id: 'mock_doc_1',
        email: 'sarah.wilson@hospital.com',
        fullName: 'Dr. Sarah Wilson',
        phone: '+91 98765 43210',
        isVerified: true,
        profile: DoctorProfileModel(
          id: 'dp_1', userId: 'mock_doc_1', specialty: 'Cardiologist',
          qualification: 'MBBS, MD - Cardiology', experienceYears: 12,
          bio: 'Experienced cardiologist specializing in preventive cardiology and heart failure management.',
          consultationFee: 800, clinicName: 'Apollo Hospital',
          clinicAddress: 'Mumbai', city: 'Mumbai', avgRating: 4.9, totalReviews: 142,
          licenseNumber: 'MH-123456', isCredentialVerified: true,
        ),
      ),
      DoctorFullModel(
        id: 'mock_doc_2',
        email: 'rajesh.kumar@hospital.com',
        fullName: 'Dr. Rajesh Kumar',
        phone: '+91 99888 77666',
        isVerified: true,
        profile: DoctorProfileModel(
          id: 'dp_2', userId: 'mock_doc_2', specialty: 'General Physician',
          qualification: 'MBBS', experienceYears: 8,
          bio: 'General physician with a holistic approach to healthcare.',
          consultationFee: 500, clinicName: 'Max Healthcare',
          clinicAddress: 'Delhi', city: 'Delhi', avgRating: 4.7, totalReviews: 98,
          licenseNumber: 'DL-789012', isCredentialVerified: true,
        ),
      ),
      DoctorFullModel(
        id: 'mock_doc_3',
        email: 'emily.chen@hospital.com',
        fullName: 'Dr. Emily Chen',
        isVerified: true,
        profile: DoctorProfileModel(
          id: 'dp_3', userId: 'mock_doc_3', specialty: 'Neurologist',
          qualification: 'MBBS, DM - Neurology', experienceYears: 15,
          bio: 'Expert in neurological disorders and brain health.',
          consultationFee: 1200, clinicName: 'Fortis Hospital',
          city: 'Bangalore', avgRating: 4.9, totalReviews: 203,
        ),
      ),
      DoctorFullModel(
        id: 'mock_doc_4',
        email: 'ahmad.hassan@hospital.com',
        fullName: 'Dr. Ahmad Hassan',
        isVerified: true,
        profile: DoctorProfileModel(
          id: 'dp_4', userId: 'mock_doc_4', specialty: 'Dermatologist',
          qualification: 'MBBS, MD - Dermatology', experienceYears: 6,
          consultationFee: 600, clinicName: 'Medanta',
          city: 'Gurugram', avgRating: 4.6, totalReviews: 76,
        ),
      ),
      DoctorFullModel(
        id: 'mock_doc_5',
        email: 'priya.sharma@hospital.com',
        fullName: 'Dr. Priya Sharma',
        isVerified: true,
        profile: DoctorProfileModel(
          id: 'dp_5', userId: 'mock_doc_5', specialty: 'Pediatrician',
          qualification: 'MBBS, MD - Pediatrics', experienceYears: 10,
          consultationFee: 700, clinicName: 'AIIMS',
          city: 'New Delhi', avgRating: 4.8, totalReviews: 167,
        ),
      ),
    ];

    if (specialty == null || specialty == 'All') return doctors;
    return doctors.where((d) =>
        d.profile.specialty.toLowerCase().contains(specialty.toLowerCase())).toList();
  }

  List<ReviewModel> _mockReviews() => [
    ReviewModel(
      id: 'rev_1', appointmentId: 'apt_1', patientId: 'p1', doctorId: 'd1',
      patientName: 'Amit Khanna', rating: 5.0,
      comment: 'Dr. Wilson was incredibly thorough and patient. She explained my condition clearly. Highly recommended!',
      createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    ),
    ReviewModel(
      id: 'rev_2', appointmentId: 'apt_2', patientId: 'p2', doctorId: 'd1',
      patientName: 'Priya Mehta', rating: 4.0,
      comment: 'Good consultation experience. The video call quality was excellent and she followed up after.',
      createdAt: DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
    ),
    ReviewModel(
      id: 'rev_3', appointmentId: 'apt_3', patientId: 'p3', doctorId: 'd1',
      patientName: 'Rahul Desai', rating: 5.0,
      comment: 'Best cardiologist I\'ve consulted. Very knowledgeable and genuinely cares about her patients.',
      createdAt: DateTime.now().subtract(const Duration(days: 14)).toIso8601String(),
    ),
    ReviewModel(
      id: 'rev_4', appointmentId: 'apt_4', patientId: 'p4', doctorId: 'd1',
      patientName: 'Sneha Reddy', rating: 4.5,
      comment: 'Very professional and detailed consultation. Answered all my questions patiently.',
      createdAt: DateTime.now().subtract(const Duration(days: 21)).toIso8601String(),
    ),
    ReviewModel(
      id: 'rev_5', appointmentId: 'apt_5', patientId: 'p5', doctorId: 'd1',
      patientName: 'Vikram Singh', rating: 5.0,
      comment: 'Excellent diagnosis and treatment plan. My condition has improved significantly.',
      createdAt: DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
    ),
  ];
}
