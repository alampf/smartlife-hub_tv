import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa tu proveedor de Supabase
import '../../../core/network/supabase_provider.dart';
import '../widgets/dashboard_tab_view.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  // Función para cerrar la sesión de Supabase con confirmación
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres salir de SmartLife Hub?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(supabaseAuthProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Definimos las pestañas dinámicamente para poder inyectar código si es necesario,
    // o simplemente para renderizar el contenido correspondiente.
    final List<Widget> tabs = [
      const DashboardTabView(
        title: 'Inicio',
        subtitle: 'Resumen general de tu bienestar y actividad diaria.',
        icon: Icons.home_outlined,
      ),
      const DashboardTabView(
        title: 'Estrés',
        subtitle: 'Seguimiento visual para tus niveles de estrés.',
        icon: Icons.spa_outlined,
      ),
      const DashboardTabView(
        title: 'Salud',
        subtitle: 'Indicadores principales de salud en un solo espacio.',
        icon: Icons.favorite_border,
      ),
      const DashboardTabView(
        title: 'Concentración',
        subtitle: 'Herramientas y métricas para mantener el enfoque.',
        icon: Icons.psychology_outlined,
      ),
      // Pestaña de Perfil con el botón de cerrar sesión integrado abajo
      Column(
        children: [
          const Expanded(
            child: DashboardTabView(
              title: 'Perfil',
              subtitle: 'Tu información personal y preferencias de la app.',
              icon: Icons.person_outline,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50), // Botón ancho y estilizado
                side: const BorderSide(color: Colors.redAccent, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: tabs,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.spa_outlined),
            label: 'Estrés',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Salud',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_outlined),
            label: 'Concentración',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}