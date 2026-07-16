import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartlife_hub/src/features/auth/presentation/screens/login_screen.dart';
import '../../core/network/supabase_provider.dart';

// Importa aquí tu pantalla de Dashboard o la vista principal de la app
// import '../../dashboard/presentation/dashboard_screen.dart'; 

class RootScreen extends ConsumerWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchamos el estado de autenticación en tiempo real
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      data: (data) {
        final session = data.session;
        if (session != null) {
          // 🔓 ¡Usuario autenticado! Retorna la pantalla principal de tu app
          // Reemplaza esto con tu Dashboard real cuando lo tengas listo
          return const PlaceholderDashboard(); 
        } else {
          // 🔒 Sin sesión activa. Retorna el Login
          return const LoginScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(), // Pantalla de carga mientras verifica
        ),
      ),
      error: (error, stack) => Scaffold(
        body: Center(
          child: Text('Error al verificar la sesión: $error'),
        ),
      ),
    );
  }
}

// Pantalla temporal para probar que entraste con éxito
class PlaceholderDashboard extends ConsumerWidget {
  const PlaceholderDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartLife Hub - Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Cerrar sesión con el provider de Riverpod
              ref.read(supabaseAuthProvider).signOut();
            },
          ),
        ],
      ),
      body: const Center(
        child: Text('¡Bienvenido a tu Dashboard de Bienestar! 🎉'),
      ),
    );
  }
}