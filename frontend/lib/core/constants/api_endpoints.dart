/// API endpoint constants.
class ApiEndpoints {
  ApiEndpoints._();

  // Change this to your server URL
  static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator
  static const String baseUrlWeb = 'http://localhost:8000';
  static const String apiPrefix = '/api/v1';

  // ── Auth ──
  static const String register = '$apiPrefix/auth/register';
  static const String login = '$apiPrefix/auth/login';
  static const String refreshToken = '$apiPrefix/auth/refresh';
  static const String me = '$apiPrefix/auth/me';

  // ── Doctors ──
  static const String doctors = '$apiPrefix/doctors';
  static String doctorDetail(String id) => '$apiPrefix/doctors/$id';
  static String doctorAvailability(String id) =>
      '$apiPrefix/doctors/$id/availability';
  static const String doctorProfile = '$apiPrefix/doctors/profile';
  static const String createAvailability = '$apiPrefix/doctors/availability';
  static String deleteAvailability(String id) =>
      '$apiPrefix/doctors/availability/$id';

  // ── Patients ──
  static const String patientProfile = '$apiPrefix/patients/profile';
  static const String updateUser = '$apiPrefix/patients/user';

  // ── Appointments ──
  static const String appointments = '$apiPrefix/appointments';
  static String appointmentDetail(String id) => '$apiPrefix/appointments/$id';
  static String acceptAppointment(String id) =>
      '$apiPrefix/appointments/$id/accept';
  static String rejectAppointment(String id) =>
      '$apiPrefix/appointments/$id/reject';
  static String cancelAppointment(String id) =>
      '$apiPrefix/appointments/$id/cancel';
  static String rescheduleAppointment(String id) =>
      '$apiPrefix/appointments/$id/reschedule';
  static String completeAppointment(String id) =>
      '$apiPrefix/appointments/$id/complete';

  // ── Reviews ──
  static const String reviews = '$apiPrefix/reviews';
  static String doctorReviews(String id) => '$apiPrefix/reviews/doctor/$id';

  // ── Admin ──
  static const String adminDashboard = '$apiPrefix/admin/dashboard';
  static const String adminUsers = '$apiPrefix/admin/users';
  static String blockUser(String id) => '$apiPrefix/admin/users/$id/block';
  static String verifyDoctor(String id) =>
      '$apiPrefix/admin/doctors/$id/verify';
  static String activateDoctor(String id) =>
      '$apiPrefix/admin/doctors/$id/activate';
}
