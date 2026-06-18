import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:api_mundial/app.dart';
import 'package:api_mundial/core/config/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  ApiConfig.setFdKey(dotenv.env['FotballDataApi'] ?? '');
  await initializeDateFormatting('es');
  runApp(const MundialApp());
}
