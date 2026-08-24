// lib/src/features/health/presentation/daily_metrics_provider.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartlife_hub/src/features/health/data/daily_metrics_repository.dart';
import 'package:smartlife_hub/src/features/health/domain/daily_metrics.dart';
import '../../../core/network/supabase_provider.dart';

/// Provider que provee una instancia de DailyMetricsRepository
final dailyMetricsRepositoryProvider = Provider<DailyMetricsRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return DailyMetricsRepository(supabase);
});

/// AsyncNotifier para administrar el estado de las métricas diarias en la UI y sincronizarlas con Supabase
class DailyMetricsNotifier extends AsyncNotifier<DailyMetrics> {
  Timer? _midnightTimer;
  DateTime _lastDate = DateTime.now();

  @override
  FutureOr<DailyMetrics> build() async {
    _lastDate = DateTime.now();
    _scheduleMidnightReset();

    // Cancelar el Timer si el provider se destruye
    ref.onDispose(() {
      _midnightTimer?.cancel();
    });

    final repository = ref.watch(dailyMetricsRepositoryProvider);
    return await repository.getTodayMetrics();
  }

  /// Calcula el tiempo restante hasta la medianoche y programa la recarga automática
  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();

    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final timeUntilMidnight = nextMidnight.difference(now);

    _midnightTimer = Timer(timeUntilMidnight, () {
      // Al llegar a las 12:00 AM, invalidamos el Provider para pedir datos del nuevo día
      ref.invalidateSelf();
    });
  }

  /// Verifica si la fecha actual cambió (por si la app estuvo suspendida durante la medianoche)
  void checkDateChange() {
    final now = DateTime.now();
    if (now.day != _lastDate.day ||
        now.month != _lastDate.month ||
        now.year != _lastDate.year) {
      _lastDate = now;
      ref.invalidateSelf();
    }
  }

  // --- Métodos de actualización de métricas ---

  Future<void> addSteps(int count) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(steps: current.steps + count);
    await _updateStateAndSave(updated);
  }

  Future<void> addWater(int ml) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(waterMl: current.waterMl + ml);
    await _updateStateAndSave(updated);
  }

  Future<void> addCalories(int kcal) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(calories: current.calories + kcal);
    await _updateStateAndSave(updated);
  }

  Future<void> addActiveMinutes(int minutes) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(activeMinutes: current.activeMinutes + minutes);
    await _updateStateAndSave(updated);
  }

  /// Actualiza la interfaz localmente de inmediato (UI optimista) y guarda el cambio en Supabase
  Future<void> _updateStateAndSave(DailyMetrics metrics) async {
    state = AsyncData(metrics);
    try {
      final repository = ref.read(dailyMetricsRepositoryProvider);
      final savedMetrics = await repository.saveMetrics(metrics);
      state = AsyncData(savedMetrics);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

/// Provider principal consumible desde la interfaz de usuario
final dailyMetricsProvider =
    AsyncNotifierProvider<DailyMetricsNotifier, DailyMetrics>(
  DailyMetricsNotifier.new,
);