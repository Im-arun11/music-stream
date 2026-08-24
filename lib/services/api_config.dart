/// Centralised API configuration for the Measure backend.
///
/// Change [baseUrl] depending on your environment:
///
/// - **Android Emulator** → `http://10.0.2.2:8000`
///   (10.0.2.2 is the emulator's alias for the host machine's localhost)
///
/// - **Physical Android device on same Wi-Fi** → `http://192.168.x.x:8000`
///   (replace with your computer's local IP; run `ipconfig` on Windows)
///
/// - **iOS Simulator** → `http://localhost:8000`
///
/// - **Web (Chrome)** → `http://localhost:8000`
class ApiConfig {
  ApiConfig._();

  /// The base URL of the Measure backend.
  ///
  /// Switch depending on your target:
  ///   Web / Desktop / iOS Simulator → http://localhost:8000
  ///   Android Emulator              → http://10.0.2.2:8000
  ///   Physical device (same Wi-Fi)  → http://192.168.x.x:8000
  static const String baseUrl = 'http://localhost:8000';
  // static const String baseUrl = 'http://10.0.2.2:8000';  // Android emulator

  /// Search endpoint path.
  static const String searchPath = '/api/search';

  /// Health check endpoint path.
  static const String healthPath = '/api/health';
}
