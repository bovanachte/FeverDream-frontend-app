import 'package:firebase_auth/firebase_auth.dart';

const String kBackendBaseUrl = "https://tbc-fever-dream.com/api/v1";

/// Default timeout applied to every HTTP request.
const kApiTimeout = Duration(seconds: 15);
const String kCompanionBaseUrl = "https://tbc-fever-dream.com/companion/api/v1";

/// Returns HTTP headers including an Authorization Bearer token if a Firebase user is signed in.
/// Returns headers without a token if Firebase is not initialized or no user is signed in.
Future<Map<String, String>> authHeaders({bool json = false}) async {
  String? token;
  try {
    token = await FirebaseAuth.instance.currentUser?.getIdToken();
  } catch (_) {
    // Firebase not initialized (e.g. in test environment) — proceed without token.
  }
  return {
    if (json) 'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };
}
