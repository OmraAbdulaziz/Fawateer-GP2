import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/app_state.dart';

Future<void> main() async {
  // Needed to use plugins (secure storage, Firebase) before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Uses android/app/google-services.json; needed for push notifications.
  await Firebase.initializeApp();

  // Show dates with 0-9 digits in Arabic too, to match the amounts.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);

  final appState = AppState();
  appState.restoreLogin();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const FawateerApp(),
    ),
  );
}
