import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();

    // 1. Validación básica de campo vacío
    if (email.isEmpty) {
      _showMessage('Por favor, ingresa tu correo electrónico.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Solicitamos a Supabase el envío del OTP (One-Time Password)
      await ref.read(supabaseAuthProvider).resetPasswordForEmail(email);

      if (mounted) {
        _showMessage(
          'Código de verificación enviado correctamente.',
          isError: false,
        );
        // Navegamos a la pantalla de verificación pasando el correo en la ruta o como extra
        context.push(AppRoutes.verifyOtp, extra: email);
      }
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage('Ocurrió un error al enviar el código.', isError: true);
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

          // Título y subtítulo limpios (sin el icono de AuthHeader)
          Text(
            'Recuperar contraseña',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ingresa tu correo y te enviaremos un código',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 32),

          AuthTextField(
            controller: _emailController,
            label: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 24),

          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : FilledButton(
                  onPressed: _handleSendOtp,
                  child: const Text('Enviar código'),
                ),
          const SizedBox(height: 16),

          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Volver a iniciar sesión'),
          ),
        ],
      ),
    );
  }
}