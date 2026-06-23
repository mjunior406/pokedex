import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/team.dart';

class TeamStorageService {
  static const String _key = 'saved_teams';

  static Future<List<Team>> loadTeams() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((t) => Team.fromJson(t)).toList();
  }

  static Future<void> saveTeams(List<Team> teams) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(teams.map((t) => t.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}