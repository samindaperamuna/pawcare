// ── Auth ───────────────────────────────────────────────────
class AuthUser {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const AuthUser({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    accessToken:  j['accessToken']  as String,
    refreshToken: j['refreshToken'] as String,
    expiresIn:    j['expiresIn']    as int,
  );
}

// ── Pet ────────────────────────────────────────────────────
class Pet {
  final String id;
  final String name;
  final String species;
  final String? breed;
  final String? gender;
  final String? dob;
  final double? weightKg;
  final bool neutered;
  final String? microchip;
  final String? insurance;
  final String? bloodType;
  final String? emoji;
  final String ownerId;

  // Enriched locally
  List<WeightEntry> weightHistory;
  List<VaccineRecord> vaccines;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    this.gender,
    this.dob,
    this.weightKg,
    required this.neutered,
    this.microchip,
    this.insurance,
    this.bloodType,
    this.emoji,
    required this.ownerId,
    this.weightHistory = const [],
    this.vaccines = const [],
  });

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
    id:        j['id']        as String,
    name:      j['name']      as String,
    species:   j['species']   as String,
    breed:     j['breed']     as String?,
    gender:    j['gender']    as String?,
    dob:       j['dob']       as String?,
    weightKg:  (j['weightKg'] as num?)?.toDouble(),
    neutered:  j['neutered']  as bool? ?? false,
    microchip: j['microchip'] as String?,
    insurance: j['insurance'] as String?,
    bloodType: j['bloodType'] as String?,
    emoji:     j['emoji']     as String?,
    ownerId:   j['ownerId']   as String? ?? '',
  );

  String get displayEmoji => emoji ?? _speciesEmoji(species);
  String get displayBreed => breed ?? species;

  static String _speciesEmoji(String species) => switch (species.toUpperCase()) {
    'DOG'    => '🐕',
    'CAT'    => '🐈',
    'RABBIT' => '🐇',
    'BIRD'   => '🐦',
    _        => '🐾',
  };
}

// ── Weight Entry ───────────────────────────────────────────
class WeightEntry {
  final String id;
  final double weightKg;
  final String recordedAt;

  const WeightEntry({
    required this.id,
    required this.weightKg,
    required this.recordedAt,
  });

  factory WeightEntry.fromJson(Map<String, dynamic> j) => WeightEntry(
    id:         j['id']         as String,
    weightKg:   (j['weightKg']  as num).toDouble(),
    recordedAt: j['recordedAt'] as String,
  );

  String get shortMonth {
    try {
      final parts = recordedAt.split('-');
      const months = ['','Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      return months[int.parse(parts[1])];
    } catch (_) {
      return recordedAt;
    }
  }
}

// ── Vaccine Record ─────────────────────────────────────────
class VaccineRecord {
  final String id;
  final String vaccineName;
  final String? givenDate;
  final String? dueDate;
  final String status; // DONE | DUE_SOON | UPCOMING | OVERDUE

  const VaccineRecord({
    required this.id,
    required this.vaccineName,
    this.givenDate,
    this.dueDate,
    required this.status,
  });

  factory VaccineRecord.fromJson(Map<String, dynamic> j) => VaccineRecord(
    id:          j['id']          as String,
    vaccineName: j['vaccineName'] as String,
    givenDate:   j['givenDate']   as String?,
    dueDate:     j['dueDate']     as String?,
    status:      j['status']      as String,
  );

  String get statusIcon => switch (status) {
    'DONE'     => '✅',
    'DUE_SOON' => '⚠️',
    'OVERDUE'  => '🔴',
    _          => '📋',
  };

  String get dateLabel {
    if (givenDate != null) return 'Given: $givenDate';
    if (dueDate   != null) return 'Due: $dueDate';
    return 'Scheduled';
  }
}

// ── Vet ────────────────────────────────────────────────────
class Vet {
  final String id;
  final String fullName;
  final String? specialty;
  final int experienceYears;
  final double? rating;
  final String availability; // AVAILABLE | UNAVAILABLE | ON_LEAVE
  final String? photoEmoji;
  final String? bio;

  const Vet({
    required this.id,
    required this.fullName,
    this.specialty,
    required this.experienceYears,
    this.rating,
    required this.availability,
    this.photoEmoji,
    this.bio,
  });

  factory Vet.fromJson(Map<String, dynamic> j) => Vet(
    id:              j['id']              as String,
    fullName:        j['fullName']        as String,
    specialty:       j['specialty']       as String?,
    experienceYears: j['experienceYears'] as int? ?? 0,
    rating:          (j['rating']         as num?)?.toDouble(),
    availability:    j['availability']    as String,
    photoEmoji:      j['photoEmoji']      as String?,
    bio:             j['bio']             as String?,
  );

  String get emoji => photoEmoji ?? '👨‍⚕️';
  String get displayAvailability => switch (availability) {
    'AVAILABLE'   => 'Available Today',
    'UNAVAILABLE' => 'Unavailable',
    'ON_LEAVE'    => 'On Leave',
    _             => availability,
  };
  bool get isAvailable => availability == 'AVAILABLE';
}

// ── Available Slot ─────────────────────────────────────────
class AvailableSlot {
  final String startTime;
  final String endTime;
  final bool available;

  const AvailableSlot({
    required this.startTime,
    required this.endTime,
    required this.available,
  });

  factory AvailableSlot.fromJson(Map<String, dynamic> j) => AvailableSlot(
    startTime: j['startTime'] as String,
    endTime:   j['endTime']   as String,
    available: j['available'] as bool,
  );

  String get displayTime {
    try {
      final dt = DateTime.parse(startTime).toLocal();
      final h  = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m  = dt.minute.toString().padLeft(2, '0');
      final ap = dt.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $ap';
    } catch (_) {
      return startTime;
    }
  }
}

// ── Appointment ────────────────────────────────────────────
class Appointment {
  final String id;
  final String petId;
  final String petName;
  final String? petEmoji;
  final String vetId;
  final String vetName;
  final String scheduledAt;
  final String? reason;
  final String status; // PENDING | CONFIRMED | COMPLETED | CANCELLED
  final String? notes;

  const Appointment({
    required this.id,
    required this.petId,
    required this.petName,
    this.petEmoji,
    required this.vetId,
    required this.vetName,
    required this.scheduledAt,
    this.reason,
    required this.status,
    this.notes,
  });

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
    id:          j['id']          as String,
    petId:       j['petId']       as String,
    petName:     j['petName']     as String,
    petEmoji:    j['petEmoji']    as String?,
    vetId:       j['vetId']       as String,
    vetName:     j['vetName']     as String,
    scheduledAt: j['scheduledAt'] as String,
    reason:      j['reason']      as String?,
    status:      j['status']      as String,
    notes:       j['notes']       as String?,
  );

  String get displayDate {
    try {
      final dt = DateTime.parse(scheduledAt).toLocal();
      const months = ['Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      final h  = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m  = dt.minute.toString().padLeft(2, '0');
      final ap = dt.hour >= 12 ? 'PM' : 'AM';
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year} · $h:$m $ap';
    } catch (_) {
      return scheduledAt;
    }
  }

  bool get isUpcoming =>
      status == 'CONFIRMED' || status == 'PENDING';
}
