// lib/src/features/core/network/auth_state_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Notifier que controla si el usuario está en el flujo de recuperación de contraseña.
class IsPasswordRecoveryNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setRecovery(bool value) {
    state = value;
  }
}

/// Provider global sin autoDispose
final isPasswordRecoveryProvider =
    NotifierProvider<IsPasswordRecoveryNotifier, bool>(
      IsPasswordRecoveryNotifier.new,
    );

final authSuccessMessageProvider = StateProvider<String?>((ref) => null);
