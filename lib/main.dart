import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterError, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

// Phase 0 entry point: wires up Supabase + Riverpod only.
// No business modules are initialized here yet (see Implementation Roadmap).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Debug-only error handlers: print concise one-line errors instead of
  // the default verbose dumps. The default FlutterError.dumpErrorToConsole
  // crashes with a TypeError in some environments, hiding the real error.
  if (kDebugMode) {
    FlutterError.onError = (details) {
      final exception = details.exceptionAsString();
      final truncated = exception.length > 300 ? exception.substring(0, 300) : exception;
      final library = details.library ?? 'flutter';
      
      // Print one concise line with the error
      debugPrint('[flutter-error] $library: $truncated');
      
      // Print first 6 stack frames
      final stackLines = details.stack.toString().split('\n').take(6).join('\n');
      debugPrint(stackLines);
      
      // For FlutterError, also print diagnostics
      if (details.exception is FlutterError) {
        try {
          final diagnostics = (details.exception as FlutterError).diagnostics;
          final diagnosticsLimit = diagnostics.length > 8 ? 8 : diagnostics.length;
          for (var i = 0; i < diagnosticsLimit; i++) {
            debugPrint('  ${diagnostics[i].toString()}');
          }
        } catch (_) {
          // Silently ignore if diagnostics can't be printed
        }
      }
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('[uncaught] $error');
      final stackLines = stack.toString().split('\n').take(6).join('\n');
      debugPrint(stackLines);
      return true;
    };
  }

  // Loads SUPABASE_URL / SUPABASE_ANON_KEY from .env (see .env.example).
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(
    const ProviderScope(
      child: SbaApp(),
    ),
  );
}
