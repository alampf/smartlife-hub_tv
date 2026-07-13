import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AuthHeader(
            title: 'Crea tu cuenta',
            subtitle: 'Empieza a preparar tu espacio inteligente.',
            icon: Icons.person_add_alt_outlined,
          ),
          const SizedBox(height: 32),
          const AuthTextField(
            label: 'Nombre completo',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          const AuthTextField(
            label: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          const AuthTextField(
            label: 'Contraseña',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 16),
          const AuthTextField(
            label: 'Confirmar contraseña',
            icon: Icons.verified_user_outlined,
            obscureText: true,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: () {}, child: const Text('Registrarme')),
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
