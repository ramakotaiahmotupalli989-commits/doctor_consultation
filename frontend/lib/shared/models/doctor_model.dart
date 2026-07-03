/// Doctor model — mirrors backend DoctorFullOut schema.
class DoctorProfileModel {
  final String id;
  final String userId;
  final String specialty;
  final String qualification;
  final int experienceYears;
  final String? bio;
  final double consultationFee;
  final String? clinicName;
  final String? clinicAddress;
  final String? city;
  final String? gender;
  final String? licenseNumber;
  final bool isCredentialVerified;
  final double avgRating;
  final int totalReviews;

  const DoctorProfileModel({
    required this.id,
    required this.userId,
    required this.specialty,
    required this.qualification,
    required this.experienceYears,
    this.bio,
    required this.consultationFee,
    this.clinicName,
    this.clinicAddress,
    this.city,
    this.gender,
    this.licenseNumber,
    this.isCredentialVerified = false,
    this.avgRating = 0.0,
    this.totalReviews = 0,
  });

  factory DoctorProfileModel.fromJson(Map<String, dynamic> json) => DoctorProfileModel(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    specialty: json['specialty'] as String? ?? 'General',
    qualification: json['qualification'] as String? ?? 'MBBS',
    experienceYears: json['experience_years'] as int? ?? 0,
    bio: json['bio'] as String?,
    consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
    clinicName: json['clinic_name'] as String?,
    clinicAddress: json['clinic_address'] as String?,
    city: json['city'] as String?,
    gender: json['gender'] as String?,
    licenseNumber: json['license_number'] as String?,
    isCredentialVerified: json['is_credential_verified'] as bool? ?? false,
    avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0.0,
    totalReviews: json['total_reviews'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'specialty': specialty,
    'qualification': qualification,
    'experience_years': experienceYears,
    'bio': bio,
    'consultation_fee': consultationFee,
    'clinic_name': clinicName,
    'clinic_address': clinicAddress,
    'city': city,
    'gender': gender,
    'license_number': licenseNumber,
    'is_credential_verified': isCredentialVerified,
    'avg_rating': avgRating,
    'total_reviews': totalReviews,
  };
}

class DoctorFullModel {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final bool isVerified;
  final DoctorProfileModel profile;

  const DoctorFullModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    this.isVerified = false,
    required this.profile,
  });

  factory DoctorFullModel.fromJson(Map<String, dynamic> json) => DoctorFullModel(
    id: json['id'] as String,
    email: json['email'] as String,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String?,
    avatarUrl: json['avatar_url'] as String?,
    isVerified: json['is_verified'] as bool? ?? false,
    profile: DoctorProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
  );

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}

/// Review model — mirrors backend ReviewOut schema.
class ReviewModel {
  final String id;
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final String? patientName;
  final double rating;
  final String? comment;
  final String createdAt;

  const ReviewModel({
    required this.id,
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    this.patientName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    id: json['id'] as String,
    appointmentId: json['appointment_id'] as String,
    patientId: json['patient_id'] as String,
    doctorId: json['doctor_id'] as String,
    patientName: json['patient_name'] as String?,
    rating: (json['rating'] as num).toDouble(),
    comment: json['comment'] as String?,
    createdAt: json['created_at']?.toString() ?? '',
  );

  String get initials {
    final name = patientName ?? '';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}

/// Patient health profile — mirrors backend PatientProfileOut.
class PatientProfileModel {
  final String? id;
  final String? userId;
  final String? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? allergies;
  final String? medicalConditions;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  const PatientProfileModel({
    this.id,
    this.userId,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.allergies,
    this.medicalConditions,
    this.emergencyContactName,
    this.emergencyContactPhone,
  });

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) => PatientProfileModel(
    id: json['id'] as String?,
    userId: json['user_id'] as String?,
    dateOfBirth: json['date_of_birth'] as String?,
    gender: json['gender'] as String?,
    bloodGroup: json['blood_group'] as String?,
    allergies: json['allergies'] as String?,
    medicalConditions: json['medical_conditions'] as String?,
    emergencyContactName: json['emergency_contact_name'] as String?,
    emergencyContactPhone: json['emergency_contact_phone'] as String?,
  );

  Map<String, dynamic> toUpdateJson() {
    final map = <String, dynamic>{};
    if (dateOfBirth != null) map['date_of_birth'] = dateOfBirth;
    if (gender != null) map['gender'] = gender;
    if (bloodGroup != null) map['blood_group'] = bloodGroup;
    if (allergies != null) map['allergies'] = allergies;
    if (medicalConditions != null) map['medical_conditions'] = medicalConditions;
    if (emergencyContactName != null) map['emergency_contact_name'] = emergencyContactName;
    if (emergencyContactPhone != null) map['emergency_contact_phone'] = emergencyContactPhone;
    return map;
  }
}
