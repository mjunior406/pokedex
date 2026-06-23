import 'package:flutter/material.dart';
import '../services/pokeapi_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/pokemon_card.dart';
import 'pokemon_detail_screen.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _types = const [
    'normal', 'fire', 'water', 'electric', 'grass', 'ice',
    'fighting', 'poison', 'ground', 'flying', 'psychic', 'bug',
    'rock', 'ghost', 'dragon', 'dark', 'steel', 'fairy',
  ];

  List<Map<String, dynamic>> _allPokemon = [];
  List<Map<String, dynamic>> _filteredPokemon = [];
  String? _selectedType;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPokemon();
  }

  Future<void> _loadPokemon() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final list = await PokeApiService.fetchList(limit: 2000);
      setState(() {
        _allPokemon = list;
        _filteredPokemon = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar Pokémon. Verifique sua conexão.';
        _loading = false;
      });
    }
  }

  Future<void> _applyTypeFilter(String? type) async {
    setState(() {
      _selectedType = type;
      _loading = true;
      _errorMessage = null;
    });

    if (type == null) {
      setState(() {
        _filteredPokemon = _allPokemon;
        _loading = false;
      });
      return;
    }

    try {
      final names = await PokeApiService.fetchByType(type);
      final nameSet = names.toSet();
      setState(() {
        _filteredPokemon =
            _allPokemon.where((p) => nameSet.contains(p['name'])).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao filtrar por tipo.';
        _loading = false;
      });
    }
  }

  void _applySearch(String query) {
    setState(() {
      final base = _allPokemon;
      if (query.isEmpty) {
        if (_selectedType == null) {
          _filteredPokemon = base;
        }
        // Se houver tipo selecionado e busca vazia, mantém o filtro de tipo atual
        // (não reaplica automaticamente aqui para evitar nova chamada à API)
      } else {
        _filteredPokemon = base
            .where((p) => p['name']
                .toString()
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _applySearch,
                  decoration: const InputDecoration(
                    labelText: 'Buscar Pokémon pelo nome',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('Todos'),
                          selected: _selectedType == null,
                          onSelected: (_) => _applyTypeFilter(null),
                        ),
                      ),
                      ..._types.map((type) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(type),
                              selected: _selectedType == type,
                              onSelected: (_) => _applyTypeFilter(type),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadPokemon,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_filteredPokemon.isEmpty) {
      return const Center(child: Text('Nenhum Pokémon encontrado.'));
    }
    return ListView.builder(
  itemCount: _filteredPokemon.length,
  itemBuilder: (context, index) {
    final p = _filteredPokemon[index];
    final name = p['name'] as String;
    final url = p['url'] as String;
    return PokemonCard(
      index: index,
      name: name,
      url: url,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PokemonDetailScreen(pokemonName: name),
          ),
        );
      },
    );
  },
);
  }
}