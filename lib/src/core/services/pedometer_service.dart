// lib/src/core/services/pedometer_service.dart

import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class PedometerService {
  StreamSubscription<StepCount>? _stepCountSubscription;
  StreamSubscription<PedestrianStatus>? _pedestrianStatusSubscription;

  /// Solicita el permiso de reconocimiento de actividad nativo
  Future<bool> requestPermission() async {
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  /// Verifica si el permiso ya fue concedido
  Future<bool> checkPermission() async {
    final status = await Permission.activityRecognition.status;
    return status.isGranted;
  }

  /// Escucha el sensor de pasos del dispositivo
  void listenStepCount({
    required void Function(int steps) onStepCount,
    required void Function(dynamic error) onError,
  }) {
    _stepCountSubscription = Pedometer.stepCountStream.listen(
      (StepCount event) => onStepCount(event.steps),
      onError: onError,
    );
  }

  /// Escucha el estado de movimiento (walking, stopped, unknown)
  void listenPedestrianStatus({
    required void Function(String status) onStatusChanged,
    required void Function(dynamic error) onError,
  }) {
    _pedestrianStatusSubscription = Pedometer.pedestrianStatusStream.listen(
      (PedestrianStatus event) => onStatusChanged(event.status),
      onError: onError,
    );
  }

  /// Cancela las suscripciones activas
  void dispose() {
    _stepCountSubscription?.cancel();
    _pedestrianStatusSubscription?.cancel();
  }
}