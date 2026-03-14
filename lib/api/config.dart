// import 'dart:io';
//
// String get kBackendBaseUrl {
//   if (Platform.isAndroid) {
//     // Android emulator uses 10.0.2.2 to access host machine's localhost
//     return "http://10.0.2.2:8000/api/v1";
//   } else if (Platform.isIOS) {
//     // iOS simulator can access localhost directly
//     // For physical device, replace 'localhost' with your computer's IP (e.g., "192.168.1.100")
//     return "http://192.168.1.166:8000/api/v1";
//   }
//   // Fallback for other platforms
//   return "http://localhost:8000/api/v1";
// }

String kBackendBaseUrl = "https://tbc-fever-dream.com/api/v1";
const String kCompanionBaseUrl = "https://tbc-fever-dream.com/companion/api/v1";
