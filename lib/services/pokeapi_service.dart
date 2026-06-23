import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokeApiService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';

  // Lista paginada de nomes/ids (para a Pokédex)
  static Future<List<Map<String, dynamic>>> fetchList({
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await http.get(
      Uri.parse('$baseUrl/pokemon?limit=$limit&offset=$offset'),
    );
    if (res.statusCode != 200) {
      throw Exception('Erro ao buscar lista de Pokémon');
    }
    final data = jsonDecode(res.body);
    return List<Map<String, dynamic>>.from(data['results']);
  }

  // Detalhe de um Pokémon específico (por nome ou id)
  static Future<Pokemon> fetchPokemon(String nameOrId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/pokemon/${nameOrId.toLowerCase()}'),
    );
    if (res.statusCode != 200) {
      throw Exception('Pokémon não encontrado');
    }
    return Pokemon.fromJson(jsonDecode(res.body));
  }

  // Filtro por tipo
  static Future<List<String>> fetchByType(String type) async {
    final res = await http.get(Uri.parse('$baseUrl/type/$type'));
    if (res.statusCode != 200) {
      throw Exception('Tipo não encontrado');
    }
    final data = jsonDecode(res.body);
    return (data['pokemon'] as List)
        .map((p) => p['pokemon']['name'] as String)
        .toList();
  }
}