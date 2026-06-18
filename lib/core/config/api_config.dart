class ApiConfig {
  ApiConfig._();
  static String _fdKey = '';
  static String get fdKey => _fdKey;
  static void setFdKey(String v) => _fdKey = v;
  static const String wc26 = 'https://worldcup26.ir';
  static const String fd = 'https://api.football-data.org/v4';
  static final DateTime start = DateTime(2026, 6, 11);
  static final DateTime end = DateTime(2026, 7, 19);
  static const Duration timeout = Duration(seconds: 8);
}
