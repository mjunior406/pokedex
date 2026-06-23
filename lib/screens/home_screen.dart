import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';
import 'pokedex_screen.dart';
import 'teambuilder_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex Teambuilder'),
      ),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            const Icon(Icons.catching_pokemon, size: 100, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'Bem-vindo, Treinador!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            _MenuButton(
              icon: Icons.catching_pokemon,
              label: 'Pokédex',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PokedexScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              icon: Icons.groups,
              label: 'Meus Times',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TeambuilderScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontSize: 16)),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        side: const BorderSide(color: Colors.red),
      ),
    );
  }
}