// lib/src/features/health/presentation/providers/step_counter_provider.dart

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/services/pedometer_service.dart';

class StepCounterState {
  final int steps;
  final String pedestrianStatus;
  final bool isPermissionGranted;
  final String? errorMessage;

  const StepCounterState({
    this.steps = 0,
    this.pedestrianStatus = 'Desconocido',
    this.isPermissionGranted = false,
    this.errorMessage,
  });

  double get kilometers => (steps * 0.762) / 1000;
  String get kilometersFormatted => kilometers.toStringAsFixed(1);
  
  double get calories => steps * 0.04;
  
  String get caloriesFormatted => calories.toStringAsFixed(0);
  
  // En tu StepCounterState o en el StepCounterNotifier
  int get activeMinutes => (steps / 100).floor(); // 100 pasos ≈ 1 minuto activo

  StepCounterState copyWith({
    int? steps,
    String? pedestrianStatus,
    bool? isPermissionGranted,
    String? errorMessage,
  }) {
    return StepCounterState(
      steps: steps ?? this.steps,
      pedestrianStatus: pedestrianStatus ?? this.pedestrianStatus,
      isPermissionGranted: isPermissionGranted ?? this.isPermissionGranted,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Usamos Notifier en lugar de StateNotifier
class StepCounterNotifier extends Notifier<StepCounterState> {
  late final PedometerService _pedometerService;

  @override
  StepCounterState build() {
    _pedometerService = ref.watch(pedometerServiceProvider);
    
    // Al destruirse el provider se liberan los streams del servicio
    ref.onDispose(() {
      _pedometerService.dispose();
    });

    // Iniciar verificación
    Future.microtask(() => activarPodometro());

    return const StepCounterState();
  }

  Future<void> activarPodometro() async {
    final status = await Permission.activityRecognition.request();

    if (status.isGranted) {
      state = state.copyWith(isPermissionGranted: true, errorMessage: null);
      _startListening();
    } else if (status.isDenied) {
      state = state.copyWith(
        isPermissionGranted: false,
        errorMessage: 'Permiso de reconocimiento de actividad denegado.',
      );
    } else if (status.isPermanentlyDenied) {
      state = state.copyWith(
        isPermissionGranted: false,
        errorMessage: 'Permiso bloqueado. Actívalo en los ajustes de tu dispositivo.',
      );
      await openAppSettings();
    }
  }

  void _startListening() {
    _pedometerService.listenStepCount(
      onStepCount: (steps) {
        state = state.copyWith(steps: steps);
      },
      onError: (error) {
        state = state.copyWith(
          errorMessage: 'Error en el sensor de pasos: $error',
        );
      },
    );

    _pedometerService.listenPedestrianStatus(
      onStatusChanged: (status) {
        state = state.copyWith(pedestrianStatus: status);
      },
      onError: (error) {
        state = state.copyWith(pedestrianStatus: 'No disponible');
      },
    );
  }
}

final pedometerServiceProvider = Provider<PedometerService>((ref) {
  return PedometerService();
});

// Declaración del NotifierProvider actualizado
final stepCounterProvider =
    NotifierProvider<StepCounterNotifier, StepCounterState>(StepCounterNotifier.new);