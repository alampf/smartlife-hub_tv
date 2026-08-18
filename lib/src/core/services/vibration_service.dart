import 'package:flutter_riverpod/flutter_riverpod.dart';

final vibrationServiceProvider = Provider<VibrationService>(
  (ref) => VibrationService(),
);

class VibrationService {
  Future<void> lightImpact() async {}
}
