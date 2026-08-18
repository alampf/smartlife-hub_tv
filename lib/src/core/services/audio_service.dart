import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioServiceProvider = Provider<AudioService>((ref) => AudioService());

class AudioService {
  Future<void> prepareAmbientTrack(String trackId) async {}

  Future<void> play() async {}

  Future<void> pause() async {}

  Future<void> stop() async {}
}
