import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartlife_hub/src/app/app.dart';

void main() {
  testWidgets('builds the app shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartLifeHubApp()));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('SmartLife Hub'), findsOneWidget);
  });
}
