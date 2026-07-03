/// App router configuration using GoRouter with auth guards.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/views/login_page.dart';
import '../../features/auth/views/register_page.dart';
import '../../features/auth/views/role_selection_page.dart';
import '../../features/patient/home/views/patient_home_page.dart';
import '../../features/patient/search/views/doctor_search_page.dart';
import '../../features/patient/search/views/doctor_detail_page.dart';
import '../../features/patient/booking/views/slot_selection_page.dart';
import '../../features/patient/booking/views/booking_confirmation_page.dart';
import '../../features/patient/appointments/views/appointments_list_page.dart';
import '../../features/patient/appointments/views/appointment_detail_page.dart';
import '../../features/patient/profile/views/patient_profile_page.dart';
import '../../features/doctor/home/views/doctor_home_page.dart';
import '../../features/doctor/availability/views/manage_slots_page.dart';
import '../../features/doctor/appointments/views/doctor_appointments_page.dart';
import '../../features/doctor/profile/views/doctor_profile_page.dart';
import '../../features/patient/shell/patient_shell.dart';
import '../../features/doctor/shell/doctor_shell.dart';

// New Imports
import '../../features/doctor/appointments/views/doctor_appointment_detail_page.dart';
import '../../features/patient/profile/views/edit_patient_profile_page.dart';
import '../../features/doctor/profile/views/edit_doctor_profile_page.dart';
import '../../features/patient/profile/views/health_records_page.dart';
import '../../features/patient/profile/views/payment_methods_page.dart';
import '../../features/doctor/profile/views/doctor_reviews_page.dart';
import '../../features/doctor/profile/views/doctor_earnings_page.dart';
import '../../features/doctor/profile/views/doctor_qualifications_page.dart';
import '../../shared/views/notifications_settings_page.dart';
import '../../shared/views/help_support_page.dart';
import '../../shared/views/about_page.dart';

// ── Route names ──
class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const roleSelection = '/role-selection';

  // Patient
  static const patientHome = '/patient';
  static const doctorSearch = '/patient/search';
  static const doctorDetail = '/patient/doctor/:id';
  static const slotSelection = '/patient/doctor/:id/book';
  static const bookingConfirmation = '/patient/booking-confirmation';
  static const patientAppointments = '/patient/appointments';
  static const appointmentDetail = '/patient/appointment/:id';
  static const patientProfile = '/patient/profile';
  
  // Patient sub-pages
  static const editPatientProfile = '/patient/profile/edit';
  static const healthRecords = '/patient/profile/records';
  static const paymentMethods = '/patient/profile/payments';

  // Doctor
  static const doctorHome = '/doctor';
  static const manageSlots = '/doctor/slots';
  static const doctorAppointments = '/doctor/appointments';
  static const doctorProfile = '/doctor/profile';

  // Doctor sub-pages
  static const editDoctorProfile = '/doctor/profile/edit';
  static const doctorReviews = '/doctor/profile/reviews';
  static const doctorEarnings = '/doctor/profile/earnings';
  static const doctorQualifications = '/doctor/profile/qualifications';
  static const doctorAppointmentDetail = '/doctor/appointment/:id';

  // Shared sub-pages
  static const notificationsSettings = '/shared/notifications';
  static const helpSupport = '/shared/help';
  static const about = '/shared/about';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.roleSelection;

      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      if (isLoggedIn && isAuthRoute) {
        final role = authState.user?.role;
        if (role == 'doctor') return AppRoutes.doctorHome;
        return AppRoutes.patientHome;
      }

      return null;
    },
    routes: [
      // ── Auth ──
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final role = state.extra as String? ?? 'patient';
          return RegisterPage(role: role);
        },
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (context, state) => const RoleSelectionPage(),
      ),

      // ── Patient Shell ──
      ShellRoute(
        builder: (context, state, child) => PatientShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.patientHome,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PatientHomePage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.patientAppointments,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AppointmentsListPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.patientProfile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PatientProfilePage(),
            ),
          ),
        ],
      ),

      // ── Patient routes (outside shell for full-screen) ──
      GoRoute(
        path: AppRoutes.doctorSearch,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final specialty = extra?['specialty'] as String?;
          return DoctorSearchPage(initialSpecialty: specialty);
        },
      ),
      GoRoute(
        path: AppRoutes.doctorDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DoctorDetailPage(doctorId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.slotSelection,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SlotSelectionPage(doctorId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return BookingConfirmationPage(bookingData: data);
        },
      ),
      GoRoute(
        path: AppRoutes.appointmentDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AppointmentDetailPage(appointmentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.editPatientProfile,
        builder: (context, state) => const EditPatientProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.healthRecords,
        builder: (context, state) => const HealthRecordsPage(),
      ),
      GoRoute(
        path: AppRoutes.paymentMethods,
        builder: (context, state) => const PaymentMethodsPage(),
      ),

      // ── Doctor Shell ──
      ShellRoute(
        builder: (context, state, child) => DoctorShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.doctorHome,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DoctorHomePage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.doctorAppointments,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DoctorAppointmentsPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.manageSlots,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ManageSlotsPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.doctorProfile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DoctorProfilePage(),
            ),
          ),
        ],
      ),

      // ── Doctor sub-pages ──
      GoRoute(
        path: AppRoutes.editDoctorProfile,
        builder: (context, state) => const EditDoctorProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.doctorReviews,
        builder: (context, state) => const DoctorReviewsPage(),
      ),
      GoRoute(
        path: AppRoutes.doctorEarnings,
        builder: (context, state) => const DoctorEarningsPage(),
      ),
      GoRoute(
        path: AppRoutes.doctorQualifications,
        builder: (context, state) => const DoctorQualificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.doctorAppointmentDetail,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return DoctorAppointmentDetailPage(appointmentData: data);
        },
      ),

      // ── Shared sub-pages ──
      GoRoute(
        path: AppRoutes.notificationsSettings,
        builder: (context, state) => const NotificationsSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        builder: (context, state) => const HelpSupportPage(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutPage(),
      ),
    ],
  );
});
