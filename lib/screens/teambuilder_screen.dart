import 'package:flutter/material.dart';
import '../models/team.dart';
import '../services/team_storage_service.dart';
import '../widgets/app_drawer.dart';
import 'team_editor_screen.dart';

class TeambuilderScreen extends StatefulWidget {
  const TeambuilderScreen({super.key});

  @override
  State<TeambuilderScreen> createState() => _TeambuilderScreenState();
}

class _TeambuilderScreenState extends State<TeambuilderScreen> {
  List<Team> _teams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  Future<void> _loadTeams() async {
    setState(() => _loading = true);
    final teams = await TeamStorageService.loadTeams();
    setState(() {
      _teams = teams;
      _loading = false;
    });
  }

  Future<void> _createTeam() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Novo time'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nome do time'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Criar'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final newTeam = Team(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
    );

    final updated = [..._teams, newTeam];
    await TeamStorageService.saveTeams(updated);
    setState(() => _teams = updated);
  }

  Future<void> _deleteTeam(Team team) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir time'),
        content: Text('Deseja excluir "${team.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final updated = _teams.where((t) => t.id != team.id).toList();
    await TeamStorageService.saveTeams(updated);
    setState(() => _teams = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus Times')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _createTeam,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _teams.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum time criado ainda.\nToque em "+" para começar.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: _teams.length,
                  itemBuilder: (context, index) {
                    final team = _teams[index];
                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(team.name),
                        subtitle: Text('${team.slots.length}/6 Pokémon'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTeam(team),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TeamEditorScreen(team: team),
                            ),
                          );
                          _loadTeams();
                        },
                      ),
                    );
                  },
                ),
    );
  }
}