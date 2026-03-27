// lib/core/utils/extensions.dart

import 'package:flutter/material.dart';

/// String utilities.
extension StringX on String {
  /// Capitalizes the first letter.
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

/// BuildContext utilities.
extension BuildContextX on BuildContext {
  /// Shows a floating [SnackBar] with the given [message].
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(this).colorScheme.error : null,
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
