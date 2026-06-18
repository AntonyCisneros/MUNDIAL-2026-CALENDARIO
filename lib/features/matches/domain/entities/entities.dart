class MatchE {
  final String id; final DateTime date; final String home, away, homeId, awayId; final String? homeFlag, awayFlag;
  final int homeScore, awayScore; final String group, type;
  final bool finished; final String timeElapsed; final String matchday;
  final List<ScorerE> homeScorers, awayScorers; final String? stadiumId;

  const MatchE({required this.id, required this.date, required this.home, required this.away, required this.homeId, required this.awayId, this.homeFlag, this.awayFlag, required this.homeScore, required this.awayScore, required this.group, required this.type, required this.finished, required this.timeElapsed, required this.matchday, this.homeScorers=const[], this.awayScorers=const[], this.stadiumId});

  String get homeAbbr => home.length>3?home.substring(0,3).toUpperCase():home.toUpperCase();
  String get awayAbbr => away.length>3?away.substring(0,3).toUpperCase():away.toUpperCase();
  bool get isLive => timeElapsed!='finished' && timeElapsed!='notstarted' && !finished;
  bool get isFinished => finished;
  bool get hasStarted => isLive || isFinished;
  String get scoreDisplay => hasStarted?'$homeScore - $awayScore':'vs';
  String get statusDisplay { if(isLive)return'En vivo ($timeElapsed)'; if(isFinished)return'Finalizado'; return'Programado'; }
  String get timeDisplay { final h=date.hour.toString().padLeft(2,'0'), m=date.minute.toString().padLeft(2,'0'); return'$h:$m'; }
  String get roundDisplay { switch(type){ case'group':return'Grupo $group - J$matchday'; case'r32':return'Ronda de 32'; case'r16':return'Octavos'; case'qf':return'Cuartos'; case'sf':return'Semis'; case'third':return'3er Puesto'; case'final':return'Final'; default:return type;} }
}

class ScorerE { final String player, minute; const ScorerE({required this.player, required this.minute}); }

class TeamE {
  final String id, name, fifaCode, flag, group;
  const TeamE({required this.id, required this.name, required this.fifaCode, required this.flag, required this.group});
  String get abbr => name.length>3?name.substring(0,3).toUpperCase():name.toUpperCase();
}

class GroupE { final String name; final List<GroupTeamE> teams; const GroupE({required this.name, this.teams=const[]}); }
class GroupTeamE { final String teamId; final int mp, w, l, d, pts, gf, ga, gd; const GroupTeamE({required this.teamId, required this.mp, required this.w, required this.l, required this.d, required this.pts, required this.gf, required this.ga, required this.gd}); }

class StadiumE { final String id, name, city, country; final int capacity; const StadiumE({required this.id, required this.name, required this.city, required this.country, required this.capacity}); }

class SquadE { final String name, crest, coach; final List<SquadPlayer> players; const SquadE({required this.name, required this.crest, required this.coach, this.players=const[]}); }
class SquadPlayer { final String name, position, nationality; const SquadPlayer({required this.name, required this.position, this.nationality=''}); }
