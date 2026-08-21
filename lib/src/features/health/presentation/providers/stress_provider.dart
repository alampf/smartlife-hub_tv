// lib/src/features/health/presentation/providers/stress_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StressState {
  final int level; // 0 a 100
  final List<double> weeklyLevels; // Lun a Dom (0.0 a 1.0)
  final List<String> activeTriggers;

  const StressState({
    this.level = 42,
    this.weeklyLevels = const [0.3, 0.6, 0.8, 0.4, 0.2, 0.1, 0.3],
    this.activeTriggers = const ['Carga de trabajo', 'Poco sueño'],
  });

  String get status {
    if (level < 30) return 'Estrés Bajo';
    if (level < 70) return 'Estrés Moderado';
    return 'Estrés Alto';
  }

  Color get statusColor {
    if (level < 30) return Colors.green;
    if (level < 70) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  String get statusMessage {
    if (level < 30) {
      return 'Te encuentras en una zona de calma. Excelente momento para enfocar tu energía.';
    }
    if (level < 70) {
      return 'Tu nivel está dentro de un rango manejable. Una breve pausa te vendría bien.';
    }
    return 'Tu nivel de estrés es elevado. Te recomendamos realizar una sesión de respiración guiada.';
  }

  StressState copyWith({
    int? level,
    List<double>? weeklyLevels,
    List<String>? activeTriggers,
  }) {
    return StressState(
      level: level ?? this.level,
      weeklyLevels: weeklyLevels ?? this.weeklyLevels,
      activeTriggers: activeTriggers ?? this.activeTriggers,
    );
  }
}

class StressNotifier extends Notifier<StressState> {
  @override
  StressState build() {
    return const StressState();
  }

  void updateLevel(int newLevel) {
    state = state.copyWith(level: newLevel.clamp(0, 100));
  }

  void reduceStress(int points) {
    final newLevel = (state.level - points).clamp(0, 100);
    state = state.copyWith(level: newLevel);
  }

  void toggleTrigger(String trigger) {
    final currentTriggers = List<String>.from(state.activeTriggers);
    if (currentTriggers.contains(trigger)) {
      currentTriggers.remove(trigger);
    } else {
      currentTriggers.add(trigger);
    }
    state = state.copyWith(activeTriggers: currentTriggers);
  }
}

final stressProvider = NotifierProvider<StressNotifier, StressState>(() {
  return StressNotifier();
});