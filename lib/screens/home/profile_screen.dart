import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Text(
                        user?.displayName[0] ?? 'U',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.displayName ?? 'Utilisateur',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 16),
              
              // Section informations
              _buildSection(
                context,
                'Informations du compte',
                [
                  _buildListTile(
                    context,
                    Icons.person,
                    'Nom complet',
                    user?.displayName ?? 'Non défini',
                  ),
                  _buildListTile(
                    context,
                    Icons.email,
                    'Email',
                    user?.email ?? 'Non défini',
                  ),
                  _buildListTile(
                    context,
                    Icons.calendar_today,
                    'Membre depuis',
                    user?.joinedDate != null 
                        ? '${user!.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}'
                        : 'Non défini',
                  ),
                ],
              ),
              
              // Section préférences
              _buildSection(
                context,
                'Préférences',
                [
                  _buildSwitchTile(
                    context,
                    Icons.dark_mode,
                    'Mode sombre',
                    themeProvider.isDarkMode,
                    (value) => themeProvider.toggleTheme(),
                  ),
                  _buildListTile(
                    context,
                    Icons.language,
                    'Langue',
                    'Français',
                    onTap: () {
                      // Changer la langue
                    },
                  ),
                ],
              ),
              
              // Section actions
              _buildSection(
                context,
                'Actions',
                [
                  _buildListTile(
                    context,
                    Icons.edit,
                    'Modifier le profil',
                    'Mettre à jour vos informations',
                    onTap: () {
                      // Modifier le profil
                    },
                  ),
                  _buildListTile(
                    context,
                    Icons.help,
                    'Aide et support',
                    'FAQ et contact',
                    onTap: () {
                      // Aide et support
                    },
                  ),
                  _buildListTile(
                    context,
                    Icons.info,
                    'À propos',
                    'Version 1.0.0',
                    onTap: () {
                      // À propos
                    },
                  ),
                ],
              ),
              
              // Bouton de déconnexion
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showLogoutDialog(context, authProvider);
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Déconnexion'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
      trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
    );
  }

  Widget _buildSwitchTile(BuildContext context, IconData icon, String title, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Déconnexion'),
          content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                authProvider.logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Déconnexion'),
            ),
          ],
        );
      },
    );
  }
}