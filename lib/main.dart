import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://nhzkhtifktawkkxhmktw.supabase.co',
    publishableKey: 'sb_publishable_ydNRsl3SOH8cy3-XwKhi1w_fji4nY8H',
  );
  runApp(const ProviderScope(child: SmartLifeHubApp()));
}
