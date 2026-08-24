// lib/src/features/health/presentation/providers/water_tracker_provider.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'step_counter_provider.dart';

// Estado que maneja la cantidad consumida en mililitros y la meta
class WaterTrackerState {
  final int consumedMl;
  final int targetMl;
  final bool isLoading;

  const WaterTrackerState({
    this.consumedMl = 0,
    this.targetMl = 2000,
    this.isLoading = false,
  });

  // Getters formateados en Litros
  String get consumedLitersFormatted => (consumedMl / 1000).toStringAsFixed(1);
  String get targetLitersFormatted => (targetMl / 1000).toStringAsFixed(1);
  double get progress => (consumedMl / targetMl).clamp(0.0, 1.0);

  WaterTrackerState copyWith({
    int? consumedMl,
    int? targetMl,
    bool? isLoading,
  }) {
    return WaterTrackerState(
      consumedMl: consumedMl ?? this.consumedMl,
      targetMl: targetMl ?? this.targetMl,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Notifier actualizado con integración de Supabase y Sync Completo
class WaterTrackerNotifier extends Notifier<WaterTrackerState> {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  WaterTrackerState build() {
    // Cargar los datos iniciales desde Supabase al instanciar el provider
    _loadTodayWaterFromSupabase();
    return const WaterTrackerState();
  }

  /// Carga el consumo de agua registrado en el día de hoy desde Supabase
  Future<void> _loadTodayWaterFromSupabase() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final todayStr = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('daily_metrics')
          .select('water_ml')
          .eq('user_id', user.id)
          .eq('date', todayStr)
          .maybeSingle();

      if (response != null && response['water_ml'] != null) {
        final int savedWater = response['water_ml'] as int;
        state = state.copyWith(consumedMl: savedWater);
      }
    } catch (e) {
      debugPrint('Error al cargar consumo de agua desde Supabase: $e');
    }
  }

  /// Agrega una cantidad de agua en ml y guarda TODOS los datos del día en Supabase
  Future<void> addWater({int amountMl = 250}) async {
    final newAmount = state.consumedMl + amountMl;
    state = state.copyWith(consumedMl: newAmount);
    await _syncAllMetricsToSupabase(newAmount);
  }

  /// Resta agua en caso de corrección y sincroniza todas las métricas
  Future<void> removeWater({int amountMl = 250}) async {
    final newAmount = (state.consumedMl - amountMl).clamp(0, 10000);
    state = state.copyWith(consumedMl: newAmount);
    await _syncAllMetricsToSupabase(newAmount);
  }

  /// Reinicia el conteo diario y sincroniza Supabase
  Future<void> reset() async {
    state = state.copyWith(consumedMl: 0);
    await _syncAllMetricsToSupabase(0);
  }

  /// Método privado para hacer UPSERT de TODOS los datos (pasos, calorías, distancia, tiempo activo y agua)
  Future<void> _syncAllMetricsToSupabase(int waterMl) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Lee el estado actual del Podómetro en tiempo real
      final stepState = ref.read(stepCounterProvider);

      final todayStr = DateTime.now().toIso8601String().split('T')[0];

      await _supabase.from('daily_metrics').upsert(
        {
          'user_id': user.id,
          'date': todayStr,
          'steps': stepState.steps,
          'distance_km': stepState.kilometers.toDouble(),
          'calories': stepState.calories.round(), // Se aplica .round() para parsear a Integer
          'active_minutes': stepState.activeMinutes,
          'water_ml': waterMl,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, date',
      );
      debugPrint('🟢 Sincronización completa enviada a Supabase con éxito.');
    } catch (e) {
      debugPrint('🔴 Error al sincronizar métricas en Supabase: $e');
    }
  }
}

// Provider global
final waterTrackerProvider =
    NotifierProvider<WaterTrackerNotifier, WaterTrackerState>(() {
  return WaterTrackerNotifier();
});