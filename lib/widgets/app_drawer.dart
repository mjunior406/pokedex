import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/pokedex_screen.dart';
import '../screens/teambuilder_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.red),
            child: Text(
              'Pokédex Teambuilder',
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.catching_pokemon),
            title: const Text('Pokédex'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PokedexScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups),
            title: const Text('Meus Times'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TeambuilderScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}