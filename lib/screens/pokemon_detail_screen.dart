import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../models/team.dart';
import '../services/pokeapi_service.dart';
import '../services/team_storage_service.dart';

class PokemonDetailScreen extends StatefulWidget {
  final String pokemonName;

  const PokemonDetailScreen({super.key, required this.pokemonName});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Pokemon? _pokemon;
  bool _loading = true;
  String? _errorMessage;
  bool _showAllMoves = false;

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
      final pokemon = await PokeApiService.fetchPokemon(widget.pokemonName);
      setState(() {
        _pokemon = pokemon;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar detalhes do Pokémon.';
        _loading = false;
      });
    }
  }

  Future<void> _addToTeam() async {
    if (_pokemon == null) return;

    final teams = await TeamStorageService.loadTeams();

    if (teams.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crie um time primeiro em "Meus Times".'),
        ),
      );
      return;
    }

    final selectedTeam = await showDialog<Team>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Adicionar a qual time?'),
        children: teams
            .map((team) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, team),
                  child: Text('${team.name} (${team.slots.length}/6)'),
                ))
            .toList(),
      ),
    );

    if (selectedTeam == null) return;

    if (selectedTeam.slots.length >= 6) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Esse time já tem 6 Pokémon.')),
      );
      return;
    }

    selectedTeam.slots.add(
      TeamSlot(
        pokemonId: _pokemon!.id,
        pokemonName: _pokemon!.name,
        spriteUrl: _pokemon!.spriteUrl,
      ),
    );

    final updatedTeams = teams
        .map((t) => t.id == selectedTeam.id ? selectedTeam : t)
        .toList();
    await TeamStorageService.saveTeams(updatedTeams);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_pokemon!.name} adicionado ao time!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pokemonName[0].toUpperCase() +
            widget.pokemonName.substring(1)),
        actions: [
          if (_pokemon != null)
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: _addToTeam,
              tooltip: 'Adicionar a um time',
            ),
        ],
      ),
      body: _buildBody(),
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

    final pokemon = _pokemon!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (pokemon.artworkUrl.isNotEmpty)
  Image.network(
    pokemon.artworkUrl,
    height: 220,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stackTrace) =>
        const Icon(Icons.catching_pokemon, size: 100),
  ),
          const SizedBox(height: 8),
          Text(
            '#${pokemon.id} ${pokemon.name[0].toUpperCase()}${pokemon.name.substring(1)}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: pokemon.types
                .map((type) => Chip(label: Text(type)))
                .toList(),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Status base',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          ...pokemon.stats.entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(width: 120, child: Text(entry.key)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (entry.value / 255).clamp(0, 1),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(entry.value.toString()),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Habilidades',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          Wrap(
            spacing: 8,
            children: pokemon.abilities
                .map((a) => Chip(label: Text(a)))
                .toList(),
          ),
          const SizedBox(height: 20),
Align(
  alignment: Alignment.centerLeft,
  child: Text('Movimentos (${pokemon.moves.length})',
      style: Theme.of(context).textTheme.titleMedium),
),
const SizedBox(height: 8),
Wrap(
  spacing: 8,
  runSpacing: 4,
  children: (_showAllMoves
          ? pokemon.moves
          : pokemon.moves.take(15).toList())
      .map((m) => Chip(label: Text(m)))
      .toList(),
),
if (pokemon.moves.length > 15)
  TextButton(
    onPressed: () => setState(() => _showAllMoves = !_showAllMoves),
    child: Text(_showAllMoves ? 'Ver menos' : 'Ver todos os movimentos'),
  ),
const SizedBox(height: 20),
        ],
      ),
    );
  }
}