import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa tu proveedor de Supabase
import '../../../core/network/supabase_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartLife Hub'),
        actions: [
          // Botón en la barra superior para cerrar sesión
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              // Llamamos a la función de cerrar sesión de Supabase mediante Riverpod
              await ref.read(supabaseAuthProvider).signOut();
              
              // 💡 NOTA: No necesitas hacer un context.go('/login') aquí.
              // Como tu AppRouter está escuchando los cambios de sesión,
              // en cuanto se complete el signOut, el router te redirigirá al Login automáticamente.
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.spa, size: 80, color: Colors.teal),
            const SizedBox(height: 16),
            const Text(
              '¡Bienvenido a tu Dashboard! 🎉',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            
            // Alternativa: Un botón grande en el centro de la pantalla
            ElevatedButton.icon(
              onPressed: () async {
                await ref.read(supabaseAuthProvider).signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión actual'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}