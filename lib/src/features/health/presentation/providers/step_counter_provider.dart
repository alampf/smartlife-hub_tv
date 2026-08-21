// lib/src/features/health/presentation/providers/step_counter_provider.dart

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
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

class StepCounterNotifier extends StateNotifier<StepCounterState> {
  final PedometerService _pedometerService;

  StepCounterNotifier(this._pedometerService) : super(const StepCounterState()) {
    activarPodometro();
  }

  /// Petición de permisos e inicio de lectura de pasos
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

  @override
  void dispose() {
    _pedometerService.dispose();
    super.dispose();
  }
}

final pedometerServiceProvider = Provider<PedometerService>((ref) {
  return PedometerService();
});

final stepCounterProvider =
    StateNotifierProvider<StepCounterNotifier, StepCounterState>((ref) {
  final pedometerService = ref.watch(pedometerServiceProvider);
  return StepCounterNotifier(pedometerService);
});