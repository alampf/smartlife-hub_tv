import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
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

  // Estado para controlar la visibilidad de la contraseña
  bool _obscurePassword = true;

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
          // Logo de la aplicación
          Center(
            child: Image.asset(
              'assets/images/app_icon.png',
              height: 90,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),

          // Título y subtítulo limpios (sin el icono de AuthHeader)
          Text(
            'Bienvenido de nuevo',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Accede a SmartLife Hub con tu correo y contraseña.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 32),

          // Campo Correo electrónico
          AuthTextField(
            controller: _emailController,
            label: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          // Campo Contraseña con toggle de visibilidad
          AuthTextField(
            controller: _passwordController,
            label: 'Contraseña',
            icon: Icons.lock_outline,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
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