class MatchEntity {
  final int id;
  final int? homeTeamId;
  final int? awayTeamId;
  final String homeTeam;
  final String awayTeam;
  final String? homeTeamTla;
  final String? awayTeamTla;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final DateTime dateTime;
  final String? venue;
  final String? group;
  final String? stage;
  final String competitionName;

  const MatchEntity({
    required this.id,
    this.homeTeamId,
    this.awayTeamId,
    required this.homeTeam,
    required this.awayTeam,
    this.homeTeamTla,
    this.awayTeamTla,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    required this.status,
    required this.dateTime,
    this.venue,
    this.group,
    this.stage,
    required this.competitionName,
  });

  bool get hasStarted {
    return status != 'SCHEDULED' &&
        status != 'TIMED' &&
        status != 'POSTPONED' &&
        status != 'CANCELLED';
  }

  bool get isLive {
    return status == 'LIVE' || status == 'IN_PLAY' || status == 'PAUSED';
  }

  String get scoreDisplay {
    if (!hasStarted) return 'vs';
    return '${homeScore ?? 0} - ${awayScore ?? 0}';
  }

  String get statusDisplay {
    switch (status) {
      case 'SCHEDULED':
      case 'TIMED':
        return 'Programado';
      case 'LIVE':
        return 'En vivo';
      case 'IN_PLAY':
        return 'En juego';
      case 'PAUSED':
        return 'Pausado';
      case 'FINISHED':
        return 'Finalizado';
      case 'AWARDED':
        return 'Finalizado';
      case 'POSTPONED':
        return 'Aplazado';
      case 'SUSPENDED':
        return 'Suspendido';
      case 'CANCELLED':
        return 'Cancelado';
      default:
        return status;
    }
  }
}
