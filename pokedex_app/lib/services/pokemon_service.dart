import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_list_item.dart';
import '../models/pokemon_detail.dart';

class PokemonService {
  static const _baseUrl = 'https://pokeapi.co/api/v2';
  static const int pageSize = 20;

  Future<List<PokemonListItem>> fetchPokemonList({int offset = 0}) async {
    final uri = Uri.parse('$_baseUrl/pokemon/?limit=$pageSize&offset=$offset');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load Pokémon list: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List;
    return results
        .map((e) => PokemonListItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PokemonDetail> fetchPokemonDetail(String nameOrId) async {
    final uri = Uri.parse('$_baseUrl/pokemon/$nameOrId/');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load Pokémon detail: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return PokemonDetail.fromJson(data);
  }

  Future<List<PokemonDetail>> fetchPokemonDetails(
    List<PokemonListItem> items,
  ) async {
    final futures = items.map((item) => fetchPokemonDetail(item.id.toString()));
    return Future.wait(futures);
  }
}
