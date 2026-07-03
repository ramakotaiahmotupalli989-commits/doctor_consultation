/// Doctor providers — Riverpod state management for doctor data.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/data/doctor_repository.dart';
import '../../../shared/models/doctor_model.dart';

final doctorRepositoryProvider = Provider((_) => DoctorRepository());

/// Search doctors with optional filters.
final doctorSearchProvider = FutureProvider.family<List<DoctorFullModel>, Map<String, String?>>((ref, params) {
  return ref.read(doctorRepositoryProvider).searchDoctors(
    query: params['query'],
    specialty: params['specialty'],
  );
});

/// Doctor detail by ID.
final doctorDetailProvider = FutureProvider.family<DoctorFullModel, String>((ref, id) {
  return ref.read(doctorRepositoryProvider).getDoctorDetail(id);
});

/// Doctor reviews by doctor ID.
final doctorReviewsProvider = FutureProvider.family<List<ReviewModel>, String>((ref, doctorId) {
  return ref.read(doctorRepositoryProvider).getDoctorReviews(doctorId);
});
