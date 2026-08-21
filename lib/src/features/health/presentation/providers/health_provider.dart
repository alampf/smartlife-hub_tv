// lib/src/features/health/presentation/providers/health_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HealthMetricsState {
  final int heartRate;
  final String bloodPressure;
  final int spo2;
  final String sleepDuration;
  final int glucose;
  final DateTime lastMeasurementTime;

  const HealthMetricsState({
    this.heartRate = 72,
    this.bloodPressure = '120/80',
    this.spo2 = 98,
    this.sleepDuration = '7h 45m',
    this.glucose = 92,
    required this.lastMeasurementTime,
  });

  String get heartRateStatus {
    if (heartRate < 60) return 'Bajo';
    if (heartRate <= 100) return 'Normal';
    return 'Elevado';
  }

  Color get heartRateStatusColor {
    if (heartRate < 60) return Colors.orange;
    if (heartRate <= 100) return Colors.green;
    return Colors.redAccent;
  }

  String get lastMeasurementFormatted {
    final diff = DateTime.now().difference(lastMeasurementTime);
    if (diff.inMinutes < 1) return 'Hace un momento';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    return 'Hace ${diff.inHours} h';
  }

  HealthMetricsState copyWith({
    int? heartRate,
    String? bloodPressure,
    int? spo2,
    String? sleepDuration,
    int? glucose,
    DateTime? lastMeasurementTime,
  }) {
    return HealthMetricsState(
      heartRate: heartRate ?? this.heartRate,
      bloodPressure: bloodPressure ?? this.bloodPressure,
      spo2: spo2 ?? this.spo2,
      sleepDuration: sleepDuration ?? this.sleepDuration,
      glucose: glucose ?? this.glucose,
      lastMeasurementTime: lastMeasurementTime ?? this.lastMeasurementTime,
    );
  }
}

class HealthNotifier extends Notifier<HealthMetricsState> {
  @override
  HealthMetricsState build() {
    return HealthMetricsState(
      lastMeasurementTime: DateTime.now().subtract(const Duration(minutes: 15)),
    );
  }

  void addManualMeasurement({
    int? heartRate,
    String? bloodPressure,
    int? spo2,
    int? glucose,
  }) {
    state = state.copyWith(
      heartRate: heartRate ?? state.heartRate,
      bloodPressure: bloodPressure ?? state.bloodPressure,
      spo2: spo2 ?? state.spo2,
      glucose: glucose ?? state.glucose,
      lastMeasurementTime: DateTime.now(),
    );
  }
}

final healthProvider = NotifierProvider<HealthNotifier, HealthMetricsState>(() {
  return HealthNotifier();
});