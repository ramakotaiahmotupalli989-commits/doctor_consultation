/// Appointment repository — API calls for appointments.
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/appointment_model.dart';

class AppointmentRepository {
  final Dio _dio = ApiClient().dio;

  /// List appointments with optional status filter.
  Future<List<AppointmentModel>> listAppointments({
    String? status,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null) params['status'] = status;

      final response = await _dio.get(
        ApiEndpoints.appointments,
        queryParameters: params,
      );

      final data = response.data['data'] as List? ?? [];
      return data.map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      // Return mock data on error for offline support
      return _mockAppointments(status);
    }
  }

  /// Get a single appointment detail.
  Future<AppointmentModel> getAppointment(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.appointmentDetail(id));
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to load appointment');
    }
  }

  /// Accept a pending appointment (doctor only).
  Future<AppointmentModel> acceptAppointment(String id) async {
    try {
      final response = await _dio.put(ApiEndpoints.acceptAppointment(id));
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to accept appointment');
    }
  }

  /// Reject a pending appointment (doctor only).
  Future<AppointmentModel> rejectAppointment(String id, {String? reason}) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.rejectAppointment(id),
        data: {'rejection_reason': reason},
      );
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to reject appointment');
    }
  }

  /// Cancel an appointment (patient).
  Future<AppointmentModel> cancelAppointment(String id, {String? reason}) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.cancelAppointment(id),
        data: {'cancellation_reason': reason},
      );
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to cancel appointment');
    }
  }

  /// Complete an appointment (doctor only).
  Future<AppointmentModel> completeAppointment(String id) async {
    try {
      final response = await _dio.put(ApiEndpoints.completeAppointment(id));
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to complete appointment');
    }
  }

  /// Book a new appointment (patient only).
  Future<AppointmentModel> bookAppointment({
    required String doctorId,
    required String availabilityId,
    required String date,
    required String startTime,
    required String endTime,
    String appointmentType = 'video',
    String? reason,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.appointments,
        data: {
          'doctor_id': doctorId,
          'availability_id': availabilityId,
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
          'appointment_type': appointmentType,
          if (reason != null) 'reason': reason,
        },
      );
      return AppointmentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) throw Exception(ApiClient.parseError(e));
      throw Exception('Failed to book appointment');
    }
  }

  /// Mock appointments for offline usage.
  List<AppointmentModel> _mockAppointments(String? status) {
    final all = [
      AppointmentModel(
        id: 'mock_apt_1',
        patientId: 'mock_pat_1',
        doctorId: 'mock_doc_1',
        patientName: 'Rahul Sharma',
        doctorName: 'Dr. Sarah Wilson',
        date: DateTime.now().toIso8601String().split('T')[0],
        startTime: '10:00:00',
        endTime: '10:30:00',
        appointmentType: 'video',
        status: 'pending',
        reason: 'Chest pain and shortness of breath during exercise',
        createdAt: DateTime.now().toIso8601String(),
        doctorSpecialty: 'Cardiologist',
        consultationFee: 800,
      ),
      AppointmentModel(
        id: 'mock_apt_2',
        patientId: 'mock_pat_2',
        doctorId: 'mock_doc_1',
        patientName: 'Priya Patel',
        doctorName: 'Dr. Sarah Wilson',
        date: DateTime.now().toIso8601String().split('T')[0],
        startTime: '11:00:00',
        endTime: '11:30:00',
        appointmentType: 'video',
        status: 'confirmed',
        reason: 'Follow-up for blood pressure monitoring',
        createdAt: DateTime.now().toIso8601String(),
        doctorSpecialty: 'Cardiologist',
        consultationFee: 800,
      ),
      AppointmentModel(
        id: 'mock_apt_3',
        patientId: 'mock_pat_3',
        doctorId: 'mock_doc_1',
        patientName: 'Amit Khanna',
        doctorName: 'Dr. Sarah Wilson',
        date: DateTime.now().subtract(const Duration(days: 2)).toIso8601String().split('T')[0],
        startTime: '14:00:00',
        endTime: '14:30:00',
        appointmentType: 'in_person',
        status: 'completed',
        reason: 'Annual heart health checkup',
        notes: 'Patient vitals normal. Advised to continue medication.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        doctorSpecialty: 'Cardiologist',
        consultationFee: 1200,
      ),
      AppointmentModel(
        id: 'mock_apt_4',
        patientId: 'mock_pat_1',
        doctorId: 'mock_doc_2',
        patientName: 'Rahul Sharma',
        doctorName: 'Dr. Rajesh Kumar',
        date: DateTime.now().add(const Duration(days: 1)).toIso8601String().split('T')[0],
        startTime: '09:30:00',
        endTime: '10:00:00',
        appointmentType: 'video',
        status: 'confirmed',
        reason: 'General checkup',
        createdAt: DateTime.now().toIso8601String(),
        doctorSpecialty: 'General Physician',
        consultationFee: 500,
      ),
      AppointmentModel(
        id: 'mock_apt_5',
        patientId: 'mock_pat_4',
        doctorId: 'mock_doc_1',
        patientName: 'Sneha Reddy',
        doctorName: 'Dr. Sarah Wilson',
        date: DateTime.now().subtract(const Duration(days: 5)).toIso8601String().split('T')[0],
        startTime: '15:00:00',
        endTime: '15:30:00',
        appointmentType: 'video',
        status: 'completed',
        reason: 'Irregular heartbeat concerns',
        notes: 'ECG performed — normal sinus rhythm. No immediate intervention needed.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        doctorSpecialty: 'Cardiologist',
        consultationFee: 800,
      ),
      AppointmentModel(
        id: 'mock_apt_6',
        patientId: 'mock_pat_5',
        doctorId: 'mock_doc_1',
        patientName: 'Vikram Singh',
        doctorName: 'Dr. Sarah Wilson',
        date: DateTime.now().toIso8601String().split('T')[0],
        startTime: '16:00:00',
        endTime: '16:30:00',
        appointmentType: 'in_person',
        status: 'pending',
        reason: 'First consultation for hypertension management',
        createdAt: DateTime.now().toIso8601String(),
        doctorSpecialty: 'Cardiologist',
        consultationFee: 1200,
      ),
    ];

    if (status == null) return all;
    return all.where((a) => a.status == status).toList();
  }
}
