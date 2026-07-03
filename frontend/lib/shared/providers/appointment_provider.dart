/// Appointment providers — Riverpod state management for appointments.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/data/appointment_repository.dart';
import '../../../shared/models/appointment_model.dart';

// ── Repository Provider ──
final appointmentRepositoryProvider = Provider((_) => AppointmentRepository());

// ── List Providers ──
final appointmentsProvider = FutureProvider.family<List<AppointmentModel>, String?>((ref, status) {
  return ref.read(appointmentRepositoryProvider).listAppointments(status: status);
});

final allAppointmentsProvider = FutureProvider<List<AppointmentModel>>((ref) {
  return ref.read(appointmentRepositoryProvider).listAppointments();
});

final pendingAppointmentsProvider = FutureProvider<List<AppointmentModel>>((ref) {
  return ref.read(appointmentRepositoryProvider).listAppointments(status: 'pending');
});

final confirmedAppointmentsProvider = FutureProvider<List<AppointmentModel>>((ref) {
  return ref.read(appointmentRepositoryProvider).listAppointments(status: 'confirmed');
});

final completedAppointmentsProvider = FutureProvider<List<AppointmentModel>>((ref) {
  return ref.read(appointmentRepositoryProvider).listAppointments(status: 'completed');
});

// ── Detail Provider ──
final appointmentDetailProvider = FutureProvider.family<AppointmentModel, String>((ref, id) {
  return ref.read(appointmentRepositoryProvider).getAppointment(id);
});

// ── Action Notifier ──
class AppointmentActionNotifier extends StateNotifier<AsyncValue<void>> {
  final AppointmentRepository _repo;
  final Ref _ref;

  AppointmentActionNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<bool> accept(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repo.acceptAppointment(id);
      _invalidateAll();
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> reject(String id, {String? reason}) async {
    state = const AsyncValue.loading();
    try {
      await _repo.rejectAppointment(id, reason: reason);
      _invalidateAll();
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> cancel(String id, {String? reason}) async {
    state = const AsyncValue.loading();
    try {
      await _repo.cancelAppointment(id, reason: reason);
      _invalidateAll();
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> complete(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repo.completeAppointment(id);
      _invalidateAll();
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  void _invalidateAll() {
    _ref.invalidate(allAppointmentsProvider);
    _ref.invalidate(pendingAppointmentsProvider);
    _ref.invalidate(confirmedAppointmentsProvider);
    _ref.invalidate(completedAppointmentsProvider);
  }
}

final appointmentActionProvider =
    StateNotifierProvider<AppointmentActionNotifier, AsyncValue<void>>((ref) {
  return AppointmentActionNotifier(ref.read(appointmentRepositoryProvider), ref);
});
