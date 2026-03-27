// lib/main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/app.dart';
import 'app/di/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Disable runtime fetching to ensure offline reliability and avoid HTTP errors.
  GoogleFonts.config.allowRuntimeFetching = false;

  await initDependencies();
  runApp(const App());
}
