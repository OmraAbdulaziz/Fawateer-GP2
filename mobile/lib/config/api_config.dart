/// The backend address. The Android emulator reaches the host computer through 10.0.2.2;
/// for a real phone: flutter run --dart-define=API_BASE_URL=http://192.168.43.10:8080
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

/// The Hub address. The app calls it only to give it the key for sensitive items (simulated card linking).
/// Override it the same way with --dart-define=HUB_BASE_URL=...
const String hubBaseUrl = String.fromEnvironment(
  'HUB_BASE_URL',
  defaultValue: 'http://10.0.2.2:8082',
);
