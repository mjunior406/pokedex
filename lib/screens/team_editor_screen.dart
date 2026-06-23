import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../models/team.dart';
import '../services/pokeapi_service.dart';
import '../services/team_storage_service.dart';

class TeamEditorScreen extends StatefulWidget {
  final Team team;

  const TeamEditorScreen({super.key, required this.team});

  @override
  State<TeamEditorScreen> createState() => _TeamEditorScreenState();
}

class _TeamEditorScreenState extends State<TeamEditorScreen> {
  late Team _team;

  @override
  void initState() {
    super.initState();
    _team = widget.team;
  }

  Future<void> _persist() async {
    final teams = await TeamStorageService.loadTeams();
    final updated =
        teams.map((t) => t.id == _team.id ? _team : t).toList();
    await TeamStorageService.saveTeams(updated);
  }

  Future<void> _removeSlot(TeamSlot slot) async {
    setState(() => _team.slots.remove(slot));
    await _persist();
  }

  Future<void> _editSlot(TeamSlot slot) async {
    try {
      final pokemon = await PokeApiService.fetchPokemon(slot.pokemonName);
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => _SlotEditorSheet(
          slot: slot,
          pokemon: pokemon,
          onSave: (ability, moves) async {
            setState(() {
              slot.chosenAbility = ability;
              slot.chosenMoves = moves;
            });
            await _persist();
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar dados do Pokémon.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_team.name)),
      body: _team.slots.isEmpty
          ? const Center(
              child: Text(
                'Time vazio.\nAdicione Pokémon pela Pokédex.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: _team.slots.length,
              itemBuilder: (context, index) {
                final slot = _team.slots[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: slot.spriteUrl.isNotEmpty
                        ? Image.network(slot.spriteUrl, width: 48)
                        : const Icon(Icons.catching_pokemon),
                    title: Text(slot.pokemonName),
                    subtitle: Text(
                      slot.chosenAbility != null
                          ? 'Habilidade: ${slot.chosenAbility}'
                          : 'Toque para configurar',
                    ),
                    onTap: () => _editSlot(slot),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeSlot(slot),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _SlotEditorSheet extends StatefulWidget {
  final TeamSlot slot;
  final Pokemon pokemon;
  final Function(String? ability, List<String> moves) onSave;

  const _SlotEditorSheet({
    required this.slot,
    required this.pokemon,
    required this.onSave,
  });

  @override
  State<_SlotEditorSheet> createState() => _SlotEditorSheetState();
}

class _SlotEditorSheetState extends State<_SlotEditorSheet> {
  String? _selectedAbility;
  final List<String> _selectedMoves = [];
  bool _showAllMoves = false;  // <- nova linha
  

  @override
  void initState() {
    super.initState();
    _selectedAbility = widget.slot.chosenAbility;
    _selectedMoves.addAll(widget.slot.chosenMoves);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.pokemon.name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Habilidade'),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedAbility,
              hint: const Text('Selecione'),
              items: widget.pokemon.abilities
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedAbility = value),
            ),
            const SizedBox(height: 16),
Text('Movimentos (escolha até 4) — ${widget.pokemon.moves.length} disponíveis'),
const SizedBox(height: 8),
Wrap(
  spacing: 8,
  runSpacing: 4,
  children: (_showAllMoves
          ? widget.pokemon.moves
          : widget.pokemon.moves.take(15).toList())
      .map((move) {
    final selected = _selectedMoves.contains(move);
    return FilterChip(
      label: Text(move),
      selected: selected,
      onSelected: (value) {
        setState(() {
          if (value) {
            if (_selectedMoves.length < 4) {
              _selectedMoves.add(move);
            }
          } else {
            _selectedMoves.remove(move);
          }
        });
      },
    );
  }).toList(),
),
if (widget.pokemon.moves.length > 15)
  TextButton(
    onPressed: () => setState(() => _showAllMoves = !_showAllMoves),
    child: Text(_showAllMoves ? 'Ver menos' : 'Ver todos os movimentos'),
  ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onSave(_selectedAbility, _selectedMoves);
                  Navigator.pop(context);
                },
                child: const Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}