import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartlife_hub/src/features/core/network/auth_state_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../core/network/supabase_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyOtp() async {
    final token = _otpController.text.trim();

    if (token.isEmpty || token.length != 8) {
      _showMessage(
        'Por favor ingresa un código válido de 8 dígitos.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Validamos el OTP de tipo recovery con Supabase
      final response = await ref
          .read(supabaseAuthProvider)
          .verifyOTP(email: widget.email, token: token, type: OtpType.recovery);

      if (response.session != null) {
        // 🟢 2. Marcamos en Riverpod que estamos en proceso de recuperación exitoso
        ref.read(isPasswordRecoveryProvider.notifier).setRecovery(true);

        TextInput.finishAutofillContext();

        if (mounted) {
          _showMessage('Código verificado correctamente.', isError: false);

          // 🟢 3. Redirigimos a la pantalla para crear la nueva contraseña
          context.go(AppRoutes.resetPassword);
        }
      } else {
        _showMessage(
          'No se pudo iniciar la sesión de recuperación.',
          isError: true,
        );
      }
    } on AuthException catch (error) {
      ref.read(isPasswordRecoveryProvider.notifier).setRecovery(false);
      _showMessage(error.message, isError: true);
    } catch (error) {
      ref.read(isPasswordRecoveryProvider.notifier).setRecovery(false);
      _showMessage(
        'Código de verificación inválido o expirado.',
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
      showBackButton: true,
      child: AutofillGroup(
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
              'Ingresa el código',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enviamos un código de 8 dígitos a ${widget.email}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 32),

            // Campo numérico limitado estrictamente a 8 dígitos
            AuthTextField(
              controller: _otpController,
              label: 'Código de 8 dígitos',
              icon: Icons.password_outlined,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
            ),
            const SizedBox(height: 24),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(
                    onPressed: _handleVerifyOtp,
                    child: const Text('Verificar código'),
                  ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cambiar correo'),
            ),
          ],
        ),
      ),
    );
  }
}