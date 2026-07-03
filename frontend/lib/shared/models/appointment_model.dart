/// Appointment model — mirrors backend AppointmentOut schema.
class AppointmentModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String? patientName;
  final String? doctorName;
  final String date;
  final String startTime;
  final String endTime;
  final String appointmentType;
  final String status;
  final String? reason;
  final String? notes;
  final String? cancellationReason;
  final String createdAt;
  final String? doctorSpecialty;
  final String? doctorAvatar;
  final String? patientAvatar;
  final double? consultationFee;

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    this.patientName,
    this.doctorName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.appointmentType,
    required this.status,
    this.reason,
    this.notes,
    this.cancellationReason,
    required this.createdAt,
    this.doctorSpecialty,
    this.doctorAvatar,
    this.patientAvatar,
    this.consultationFee,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) => AppointmentModel(
    id: json['id'] as String,
    patientId: json['patient_id'] as String,
    doctorId: json['doctor_id'] as String,
    patientName: json['patient_name'] as String?,
    doctorName: json['doctor_name'] as String?,
    date: json['date']?.toString() ?? '',
    startTime: json['start_time']?.toString() ?? '',
    endTime: json['end_time']?.toString() ?? '',
    appointmentType: json['appointment_type'] as String? ?? 'video',
    status: json['status'] as String? ?? 'pending',
    reason: json['reason'] as String?,
    notes: json['notes'] as String?,
    cancellationReason: json['cancellation_reason'] as String?,
    createdAt: json['created_at']?.toString() ?? '',
    doctorSpecialty: json['doctor_specialty'] as String?,
    doctorAvatar: json['doctor_avatar'] as String?,
    patientAvatar: json['patient_avatar'] as String?,
    consultationFee: (json['consultation_fee'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'patient_id': patientId,
    'doctor_id': doctorId,
    'patient_name': patientName,
    'doctor_name': doctorName,
    'date': date,
    'start_time': startTime,
    'end_time': endTime,
    'appointment_type': appointmentType,
    'status': status,
    'reason': reason,
    'notes': notes,
    'cancellation_reason': cancellationReason,
    'created_at': createdAt,
    'doctor_specialty': doctorSpecialty,
    'doctor_avatar': doctorAvatar,
    'patient_avatar': patientAvatar,
    'consultation_fee': consultationFee,
  };

  /// Helper to get display-friendly time
  String get displayTime {
    try {
      final parts = startTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final h12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$h12:$minute $period';
    } catch (_) {
      return startTime;
    }
  }

  /// Type display name
  String get typeDisplay =>
      appointmentType == 'video' ? 'Video Call' : 'In-Person';

  /// Status display name
  String get statusDisplay {
    switch (status) {
      case 'pending': return 'Pending';
      case 'confirmed': return 'Confirmed';
      case 'rejected': return 'Rejected';
      case 'completed': return 'Completed';
      case 'cancelled': return 'Cancelled';
      case 'rescheduled': return 'Rescheduled';
      default: return status;
    }
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isRejected => status == 'rejected';
}
