import 'package:flutter/material.dart';

import '../widgets/dashboard_tab_view.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  static const _tabs = [
    DashboardTabView(
      title: 'Inicio',
      subtitle: 'Resumen general de tu bienestar y actividad diaria.',
      icon: Icons.home_outlined,
    ),
    DashboardTabView(
      title: 'Estrés',
      subtitle: 'Seguimiento visual para tus niveles de estrés.',
      icon: Icons.spa_outlined,
    ),
    DashboardTabView(
      title: 'Salud',
      subtitle: 'Indicadores principales de salud en un solo espacio.',
      icon: Icons.favorite_border,
    ),
    DashboardTabView(
      title: 'Concentración',
      subtitle: 'Herramientas y métricas para mantener el enfoque.',
      icon: Icons.psychology_outlined,
    ),
    DashboardTabView(
      title: 'Perfil',
      subtitle: 'Tu información personal y preferencias de la app.',
      icon: Icons.person_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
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
