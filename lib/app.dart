import 'package:flutter/material.dart';
import 'package:api_mundial/core/theme/app_theme.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';
import 'package:api_mundial/features/matches/presentation/pages/home_page.dart';

class MundialApp extends StatelessWidget {
  final MatchesRepository? repository;

  const MundialApp({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mundial 2026',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomePage(repository: repository),
    );
  }
}
