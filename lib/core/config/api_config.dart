class ApiConfig {
  ApiConfig._();

  static const String apiKey = '7beb6c74b7f44ea7ad2b70d97102d2dd';

  static const String baseUrl = 'https://api.football-data.org/v4';

  static const String worldCupCode = 'WC';

  static const int worldCupSeason = 2026;

  static final DateTime tournamentStart = DateTime(2026, 6, 11);

  static final DateTime tournamentEnd = DateTime(2026, 7, 19);

  static const Duration connectTimeout = Duration(seconds: 10);

  static const Duration receiveTimeout = Duration(seconds: 15);
}
