import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const String _key = 'api_base_url';
  static const String defaultBaseUrl = 'http://10.0.2.2:8081/api';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, url);
  }
}