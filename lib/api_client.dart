import 'dart:convert';

import 'package:http/http.dart' as http;

/// Backend base URL (no trailing slash).
///
/// **Simulator / same machine:** `http://127.0.0.1:8000` is fine.
///
/// **Physical iPhone/Android:** `127.0.0.1` is the *phone itself* → connection refused.
/// Either use your Mac/PC **LAN IP** with `engine/dev_serve_mobile.sh`, or **host the API**
/// (Dockerfile in `engine/`) and set `API_BASE` to the **HTTPS** URL your host gives you
/// (better for real devices; iOS prefers TLS outside localhost).
///
/// ```bash
/// flutter run -d <device> --dart-define=API_BASE=http://192.168.x.x:8000
/// flutter run -d <device> --dart-define=API_BASE=https://your-api.example.com
/// ```
const String apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'http://127.0.0.1:8000',
);

Future<List<dynamic>> fetchExams() async {
  final uri = Uri.parse('$apiBase/api/exams');
  final res = await http.get(uri, headers: {'accept': 'application/json'});
  if (res.statusCode != 200) {
    throw Exception('Failed to load exams: ${res.statusCode}');
  }
  final data = jsonDecode(res.body) as List<dynamic>;
  return data;
}
