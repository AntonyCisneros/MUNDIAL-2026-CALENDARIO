import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:api_mundial/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('es').then((_) {
    runApp(const MundialApp());
  });
}
