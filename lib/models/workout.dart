class Workout {
  final int? id;
  final String? notes;
  final String? userId;
  final String activityType;
  final int duration;
  final int calories;
  final DateTime date;
  final double? latitude;
  final double? longitude;

  Workout({
    required this.id,
    required this.notes,
    required this.userId,
    required this.activityType,
    required this.duration,
    required this.calories,
    required this.date,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'notes': notes,
      'userId': userId,
      'activityType': activityType,
      'duration': duration,
      'calories': calories,
      'date': date.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'],
      notes: map['notes'] as String?,
      userId: map['userId'] as String?,
      activityType: map['activityType'] as String,
      duration: map['duration'],
      calories: map['calories'],
      date: DateTime.parse(map['date']),
      latitude: map['latitude'] != null ? map['latitude'] as double : null,
      longitude: map['longitude'] != null ? map['longitude'] as double : null,
    );
  }

  Workout copyWith({
    int? id,
    String? activityType,
    int? duration,
    int? calories,
    DateTime? date,
    String? notes,
    String? userId,
    double? latitude,
    double? longitude,
  }) {
    return Workout(
      id: id ?? this.id,
      activityType: activityType ?? this.activityType,
      userId: userId ?? this.userId,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude
    );
  }

  @override
  String toString() {
    return 'Workout(id: $id, activityType: $activityType, duration: $duration, calories: $calories, date: $date, notes: $notes, userId: $userId)';
  }
}
