import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  // Controladores de texto para capturar los datos
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 1. Validaciones básicas antes de mandar la petición
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('Por favor, rellena todos los campos.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showMessage(
        'La contraseña debe tener al menos 6 caracteres.',
        isError: true,
      );
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Las contraseñas no coinciden.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = ref.read(supabaseAuthProvider);

      // 2. Registrar al usuario en el sistema de autenticación de Supabase
      await auth.signUp(
        email: email,
        password: password,
        data: {'display_name': name},
      );

      // 3. Forzamos el cierre de sesión inmediato de la cuenta recién creada.
      // Esto evita que el app_router inicie sesión automáticamente.
      await auth.signOut();

      if (mounted) {
        _showMessage(
          '¡Cuenta creada con éxito! Por favor, inicia sesión.',
          isError: false,
        );

        // 4. Redirigimos manualmente a la pantalla de Login usando GoRouter
        context.go(AppRoutes.login);
      }
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(
        'Ocurrió un error inesperado al registrarte.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBackButton: true,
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

          // Título y subtítulo limpios (sin icono)
          Text(
            'Crea tu cuenta',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Empieza a preparar tu espacio inteligente.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 32),

          // Campo de Nombre
          AuthTextField(
            controller: _nameController,
            label: 'Nombre completo',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 16),

          // Campo de Correo electrónico
          AuthTextField(
            controller: _emailController,
            label: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          // Campo de Contraseña
          AuthTextField(
            controller: _passwordController,
            label: 'Contraseña',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 16),

          // Campo de Confirmar contraseña
          AuthTextField(
            controller: _confirmPasswordController,
            label: 'Confirmar contraseña',
            icon: Icons.verified_user_outlined,
            obscureText: true,
          ),
          const SizedBox(height: 24),

          // Validamos si muestra el botón o un círculo de carga
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : FilledButton(
                  onPressed: _handleRegister,
                  child: const Text('Registrarme'),
                ),
          const SizedBox(height: 16),

          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Ya tengo una cuenta'),
          ),
        ],
      ),
    );
  }
}