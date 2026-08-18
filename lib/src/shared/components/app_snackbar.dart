import 'package:flutter/material.dart';

class AppSnackbar {
  const AppSnackbar._();

  static void show(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
