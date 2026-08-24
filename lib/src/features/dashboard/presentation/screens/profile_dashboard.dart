import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartlife_hub/src/app/theme/theme_mode_provider.dart';

import '../../../core/network/supabase_provider.dart';

class ProfileDashboardView extends ConsumerWidget {
  final VoidCallback onLogout;

  const ProfileDashboardView({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Datos del usuario desde Supabase
    final user = ref.watch(supabaseAuthProvider).currentUser;
    final userEmail = user?.email ?? 'Usuario';
    final userMetadata = user?.userMetadata;
    final fullName =
        userMetadata?['full_name'] as String? ??
        userMetadata?['name'] as String? ??
        'Alan Patlani';

    // Estado del tema actual desde themeModeProvider
    final currentThemeMode = ref.watch(themeModeProvider);
    final systemBrightness = MediaQuery.of(context).platformBrightness;

    final isDarkMode = currentThemeMode == ThemeMode.dark ||
        (currentThemeMode == ThemeMode.system && systemBrightness == Brightness.dark);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Perfil',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Tu información personal y preferencias de la app.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Tarjeta de Usuario
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    child: Text(
                      fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userEmail,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Sección: Cuenta
          const _SectionTitle(title: 'Cuenta'),
          const SizedBox(height: 8),
          _ProfileOptionTile(
            icon: Icons.person_outline,
            title: 'Datos Personales',
            subtitle: 'Nombre, correo y teléfono',
            onTap: () {},
          ),
          _ProfileOptionTile(
            icon: Icons.lock_outline,
            title: 'Seguridad y Contraseña',
            subtitle: 'Cambiar contraseña y métodos de acceso',
            onTap: () {},
          ),

          const SizedBox(height: 20),

          // Sección: Preferencias de la App
          const _SectionTitle(title: 'Preferencias'),
          const SizedBox(height: 8),
          _ProfileOptionTile(
            icon: Icons.notifications_outlined,
            title: 'Notificaciones',
            subtitle: 'Recordatorios de salud y concentración',
            onTap: () {},
          ),

          // Switch interactivo para cambiar Tema
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: SwitchListTile(
              value: isDarkMode,
              onChanged: (bool value) {
                final newMode = value ? ThemeMode.dark : ThemeMode.light;
                ref.read(themeModeProvider.notifier).setThemeMode(newMode);
              },
              secondary: Icon(
                isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text(
                'Apariencia',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              subtitle: Text(
                isDarkMode ? 'Modo Oscuro' : 'Modo Claro',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Sección: Soporte
          const _SectionTitle(title: 'Soporte e Información'),
          const SizedBox(height: 8),
          _ProfileOptionTile(
            icon: Icons.help_outline,
            title: 'Centro de Ayuda',
            onTap: () {},
          ),
          _ProfileOptionTile(
            icon: Icons.info_outline,
            title: 'Acerca de SmartLife Hub',
            subtitle: 'Versión 1.0.0',
            onTap: () {},
          ),

          const SizedBox(height: 32),

          // Botón Cerrar Sesión
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            label: const Text(
              'Cerrar sesión',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: Colors.redAccent, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(fontSize: 12))
            : null,
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}