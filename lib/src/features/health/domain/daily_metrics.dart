// lib/src/features/health/domain/daily_metrics.dart
class DailyMetrics {
  final String? id;
  final String userId;
  final String date; // Formato YYYY-MM-DD
  final int steps;
  final int calories;
  final int activeMinutes;
  final int waterMl;

  const DailyMetrics({
    this.id,
    required this.userId,
    required this.date,
    this.steps = 0,
    this.calories = 0,
    this.activeMinutes = 0,
    this.waterMl = 0,
  });

  factory DailyMetrics.fromJson(Map<String, dynamic> json) {
    return DailyMetrics(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      date: json['date'] as String,
      steps: json['steps'] as int? ?? 0,
      calories: json['calories'] as int? ?? 0,
      activeMinutes: json['active_minutes'] as int? ?? 0,
      waterMl: json['water_ml'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': date,
      'steps': steps,
      'calories': calories,
      'active_minutes': activeMinutes,
      'water_ml': waterMl,
    };
  }

  DailyMetrics copyWith({
    int? steps,
    int? calories,
    int? activeMinutes,
    int? waterMl,
  }) {
    return DailyMetrics(
      id: id,
      userId: userId,
      date: date,
      steps: steps ?? this.steps,
      calories: calories ?? this.calories,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      waterMl: waterMl ?? this.waterMl,
    );
  }
}