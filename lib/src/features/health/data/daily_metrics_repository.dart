// lib/src/features/health/data/daily_metrics_repository.dart
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/daily_metrics.dart';

class DailyMetricsRepository {
  final SupabaseClient _supabase;

  DailyMetricsRepository(this._supabase);

  String get _todayDateStr => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// Obtiene las métricas del día actual o retorna una instancia en ceros si no existe registro
  Future<DailyMetrics> getTodayMetrics() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Usuario no autenticado');

    final response = await _supabase
        .from('user_daily_logs')
        .select()
        .eq('user_id', userId)
        .eq('date', _todayDateStr)
        .maybeSingle();

    if (response == null) {
      return DailyMetrics(
        userId: userId,
        date: _todayDateStr,
      );
    }

    return DailyMetrics.fromJson(response);
  }

  /// Guarda o actualiza las métricas en Supabase mediante UPSERT
  Future<DailyMetrics> saveMetrics(DailyMetrics metrics) async {
    final response = await _supabase
        .from('user_daily_logs')
        .upsert(
          metrics.toJson(),
          onConflict: 'user_id, date',
        )
        .select()
        .single();

    return DailyMetrics.fromJson(response);
  }
}