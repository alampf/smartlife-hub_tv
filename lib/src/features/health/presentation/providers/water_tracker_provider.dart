import 'package:flutter_riverpod/flutter_riverpod.dart';

// Estado que maneja la cantidad consumida en mililitros y la meta
class WaterTrackerState {
  final int consumedMl;
  final int targetMl;

  const WaterTrackerState({
    this.consumedMl = 1500, // Inicializado en 1.5 L
    this.targetMl = 2500,   // Meta de 2.5 L
  });

  // Getters formateados en Litros
  String get consumedLitersFormatted => (consumedMl / 1000).toStringAsFixed(1);
  String get targetLitersFormatted => (targetMl / 1000).toStringAsFixed(1);
  double get progress => (consumedMl / targetMl).clamp(0.0, 1.0);

  WaterTrackerState copyWith({
    int? consumedMl,
    int? targetMl,
  }) {
    return WaterTrackerState(
      consumedMl: consumedMl ?? this.consumedMl,
      targetMl: targetMl ?? this.targetMl,
    );
  }
}

// Notifier actualizado (hereda de Notifier<T>)
class WaterTrackerNotifier extends Notifier<WaterTrackerState> {
  @override
  WaterTrackerState build() {
    // El estado inicial se define dentro del método build
    return const WaterTrackerState();
  }

  /// Agrega una cantidad de agua en ml (por defecto un vaso de 250 ml)
  void addWater({int amountMl = 250}) {
    state = state.copyWith(consumedMl: state.consumedMl + amountMl);
  }

  /// Resta agua en caso de corrección
  void removeWater({int amountMl = 250}) {
    final newAmount = (state.consumedMl - amountMl).clamp(0, 10000);
    state = state.copyWith(consumedMl: newAmount);
  }

  /// Reinicia el conteo diario
  void reset() {
    state = state.copyWith(consumedMl: 0);
  }
}

// Provider global actualizado a NotifierProvider
final waterTrackerProvider =
    NotifierProvider<WaterTrackerNotifier, WaterTrackerState>(() {
  return WaterTrackerNotifier();
});