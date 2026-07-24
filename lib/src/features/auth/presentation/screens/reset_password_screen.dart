import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartlife_hub/main.dart';
import 'package:smartlife_hub/src/core/utils/toast_helper.dart';
import 'package:smartlife_hub/src/features/core/network/auth_state_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showMessage('Por favor completa ambos campos.', isError: true);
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
      final authService = ref.read(supabaseAuthProvider);

      // 1. Actualizamos la contraseña del usuario en Supabase
      await authService.updateUser(UserAttributes(password: password));

      // 2. Notificamos al gestor del SO que el proceso de autocompletado terminó
      TextInput.finishAutofillContext();

      ref.read(isPasswordRecoveryProvider.notifier).setRecovery(false);

      if (mounted) {
        ToastHelper.showSuccessToast(
          context,
          '¡Contraseña actualizada con éxito! Por favor inicia sesión.',
        );
      }

      // 3. Cerramos la sesión temporal de recuperación
      await authService.signOut();

      if (mounted) {
        context.go(AppRoutes.login);
      }
    } on AuthException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(
        'Ocurrió un error al actualizar la contraseña.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      showBackButton:
          false, // Ocultamos el botón para evitar que regresen al OTP ya usado
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const AuthHeader(
              title: 'Nueva contraseña',
              subtitle: 'Crea una contraseña segura para ingresar a tu cuenta.',
              icon: Icons.lock_reset_outlined,
            ),
            const SizedBox(height: 32),

            // Campo Nueva Contraseña
            AuthTextField(
              controller: _passwordController,
              label: 'Nueva contraseña',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.newPassword],
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            const SizedBox(height: 16),

            // Campo Confirmar Contraseña
            AuthTextField(
              controller: _confirmPasswordController,
              label: 'Confirmar nueva contraseña',
              icon: Icons.lock_outline,
              obscureText: _obscureConfirmPassword,
              autofillHints: const [AutofillHints.newPassword],
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(
                    onPressed: _handleResetPassword,
                    child: const Text('Cambiar contraseña'),
                  ),
          ],
        ),
      ),
    );
  }
}
