import 'package:api_mundial/features/matches/domain/entities/entities.dart';

// ─── worldcup26.ir parsers ───

List<ScorerE> _p(String? raw) {
  if (raw == null || raw == 'null' || raw.isEmpty) return [];
  final s = raw.replaceAll('{', '').replaceAll('}', '').replaceAll('"', '');
  final parts = s.split(',');
  final r = <ScorerE>[];
  for (final p in parts) {
    final t = p.trim(); if (t.isEmpty) continue;
    final m = RegExp(r"^(.+?)\s+(\d+\+?\d*')(?:\s*\(p\))?\s*$").firstMatch(t);
    if (m != null) r.add(ScorerE(player: m.group(1)!.trim(), minute: m.group(2)!));
  }
  return r;
}

DateTime _d(String d) { final ps = d.split(' '); final dt = ps[0].split('/'); final tm = ps[1].split(':'); return DateTime(int.parse(dt[2]), int.parse(dt[0]), int.parse(dt[1]), int.parse(tm[0]), int.parse(tm[1])); }

class MatchM {
  final String id; final DateTime date; final String home, away, homeId, awayId; final int homeScore, awayScore; final String group, type; final bool finished; final String timeElapsed, matchday; final List<ScorerE> homeScorers, awayScorers; final String? stadiumId;
  MatchM({required this.id, required this.date, required this.home, required this.away, required this.homeId, required this.awayId, required this.homeScore, required this.awayScore, required this.group, required this.type, required this.finished, required this.timeElapsed, required this.matchday, this.homeScorers=const[], this.awayScorers=const[], this.stadiumId});
  factory MatchM.fromJson(Map<String, dynamic> j) => MatchM(
    id: j['id']?.toString() ?? '', date: _d((j['local_date'] as String?) ?? '06/11/2026 13:00'),
    home: j['home_team_name_en'] as String? ?? '', away: j['away_team_name_en'] as String? ?? '',
    homeId: j['home_team_id']?.toString() ?? '', awayId: j['away_team_id']?.toString() ?? '',
    homeScore: int.tryParse((j['home_score']?.toString()) ?? '0') ?? 0, awayScore: int.tryParse((j['away_score']?.toString()) ?? '0') ?? 0,
    group: j['group'] as String? ?? '', type: j['type'] as String? ?? 'group',
    finished: (j['finished'] as String?) == 'TRUE', timeElapsed: j['time_elapsed'] as String? ?? 'notstarted',
    matchday: j['matchday']?.toString() ?? '1', stadiumId: j['stadium_id']?.toString(),
    homeScorers: _p(j['home_scorers'] as String?), awayScorers: _p(j['away_scorers'] as String?),
  );
  MatchE toE() => MatchE(id:id, date:date, home:home, away:away, homeId:homeId, awayId:awayId, homeScore:homeScore, awayScore:awayScore, group:group, type:type, finished:finished, timeElapsed:timeElapsed, matchday:matchday, stadiumId:stadiumId, homeScorers:homeScorers, awayScorers:awayScorers);
  static List<MatchE> fromList(List<dynamic> l) => l.map((j)=>MatchM.fromJson(j as Map<String,dynamic>).toE()).toList();
}

class TeamM {
  final String id, name, fifaCode, flag, group;
  TeamM({required this.id, required this.name, required this.fifaCode, required this.flag, required this.group});
  factory TeamM.fromJson(Map<String, dynamic> j) => TeamM(id:j['id']?.toString()??'', name:j['name_en'] as String? ?? '', fifaCode:j['fifa_code'] as String? ?? '', flag:j['flag'] as String? ?? '', group:j['groups'] as String? ?? '');
  TeamE toE() => TeamE(id:id, name:name, fifaCode:fifaCode, flag:flag, group:group);
  static List<TeamE> fromList(List<dynamic> l) => l.map((j)=>TeamM.fromJson(j as Map<String,dynamic>).toE()).toList();
}

class GroupM {
  final String name; final List<GroupTeamM> teams;
  GroupM({required this.name, this.teams=const[]});
  factory GroupM.fromJson(Map<String, dynamic> j) => GroupM(name:j['name'] as String? ?? '', teams:(j['teams'] as List<dynamic>?)?.map((t)=>GroupTeamM.fromJson(t as Map<String,dynamic>)).toList()??[]);
  GroupE toE() => GroupE(name:name, teams:teams.map((t)=>t.toE()).toList());
  static List<GroupE> fromList(List<dynamic> l) => l.map((j)=>GroupM.fromJson(j as Map<String,dynamic>).toE()).toList();
}

class GroupTeamM {
  final String teamId; final int mp, w, l, d, pts, gf, ga, gd;
  GroupTeamM({required this.teamId, required this.mp, required this.w, required this.l, required this.d, required this.pts, required this.gf, required this.ga, required this.gd});
  factory GroupTeamM.fromJson(Map<String, dynamic> j) => GroupTeamM(teamId:j['team_id']?.toString()??'', mp:int.tryParse((j['mp']??'0').toString())??0, w:int.tryParse((j['w']??'0').toString())??0, l:int.tryParse((j['l']??'0').toString())??0, d:int.tryParse((j['d']??'0').toString())??0, pts:int.tryParse((j['pts']??'0').toString())??0, gf:int.tryParse((j['gf']??'0').toString())??0, ga:int.tryParse((j['ga']??'0').toString())??0, gd:int.tryParse((j['gd']??'0').toString())??0);
  GroupTeamE toE() => GroupTeamE(teamId:teamId, mp:mp, w:w, l:l, d:d, pts:pts, gf:gf, ga:ga, gd:gd);
}

class StadiumM {
  final String id, name, city, country; final int capacity;
  StadiumM({required this.id, required this.name, required this.city, required this.country, required this.capacity});
  factory StadiumM.fromJson(Map<String, dynamic> j) => StadiumM(id:j['id']?.toString()??'', name:j['name_en'] as String? ?? '', city:j['city_en'] as String? ?? '', country:j['country_en'] as String? ?? '', capacity:int.tryParse((j['capacity']??'0').toString())??0);
  StadiumE toE() => StadiumE(id:id, name:name, city:city, country:country, capacity:capacity);
}

// ─── football-data.org squad parser ───

class SquadM {
  final String name, crest, coach; final List<SquadPlayer> players;
  SquadM({required this.name, required this.crest, required this.coach, this.players=const[]});
  factory SquadM.fromJson(Map<String, dynamic> j) {
    final c = j['coach'] as Map<String,dynamic>?;
    final s = (j['squad'] as List<dynamic>?)?.map((p){ final pt=p as Map<String,dynamic>; return SquadPlayer(name:pt['name'] as String? ?? '', position:pt['position'] as String? ?? '', nationality:pt['nationality'] as String? ?? ''); }).toList()??[];
    return SquadM(name: j['name'] as String? ?? '', crest: j['crest'] as String? ?? '', coach: c?['name'] as String? ?? '', players: s);
  }
  SquadE toE() => SquadE(name:name, crest:crest, coach:coach, players:players);
}
