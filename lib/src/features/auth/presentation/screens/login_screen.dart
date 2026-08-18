import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Controladores de texto para capturar las credenciales
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Por favor, rellena todos los campos.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Obtenemos las funciones de autenticación de Supabase mediante Riverpod
      final auth = ref.read(supabaseAuthProvider);

      // Petición a Supabase para iniciar sesión
      await auth.signInWithPassword(email: email, password: password);

      if (mounted) {
        context.go(AppRoutes.dashboard);
      }
    } on AuthException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError('Ocurrió un error inesperado. Inténtalo de nuevo.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess =
        GoRouterState.of(context).uri.queryParameters['success'] == 'true';
    if (isSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showSuccessMessage(
            '¡Contraseña actualizada con éxito! Por favor inicia sesión de nuevo.',
          );
        }
      });
    }

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AuthHeader(
            title: 'Bienvenido de nuevo',
            subtitle: 'Accede a SmartLife Hub con tu correo y contraseña.',
          ),
          const SizedBox(height: 32),
          AuthTextField(
            controller: _emailController,
            label: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _passwordController,
            label: 'Contraseña',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go(AppRoutes.forgotPassword),
              child: const Text('Olvidé mi contraseña'),
            ),
          ),
          const SizedBox(height: 16),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : FilledButton(
                  onPressed: _handleLogin,
                  child: const Text('Iniciar sesión'),
                ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go(AppRoutes.register),
            child: const Text('Crear una cuenta'),
          ),
        ],
      ),
    );
  }
}
