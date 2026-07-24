import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartlife_hub/src/features/core/network/auth_state_provider.dart';
import 'package:smartlife_hub/src/features/core/network/supabase_provider.dart';

import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/verify_otp_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Escuchamos los cambios de sesión de Supabase y el estado de recuperación
  final authState = ref.watch(authStateChangesProvider);
  final isRecovery = ref.watch(isPasswordRecoveryProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: ValueNotifier(authState),
    redirect: (context, state) {
      final currentLoc = state.matchedLocation;

      // Obtener la sesión mediante el provider del cliente de Supabase
      final session = ref.read(supabaseAuthProvider).currentSession;
      final isLoggedIn = session != null;

      // 🟢 1. REGLA DE RECUPERACIÓN DE CONTRASEÑA (Alta Prioridad)
      // Si la bandera está activa y el usuario está en sesión temporal de recovery:
      if (isRecovery) {
        if (currentLoc != AppRoutes.resetPassword) {
          return AppRoutes.resetPassword;
        }
        return null;
      }

      // Permite la navegación libre dentro de las pantallas previas a validar el OTP
      final isRecoveryFlowRoute =
          currentLoc == AppRoutes.forgotPassword ||
          currentLoc == AppRoutes.verifyOtp;

      if (isRecoveryFlowRoute) {
        return null;
      }

      // 2. Pantallas iniciales (Splash u Onboarding)
      final isSplashOrOnboarding =
          currentLoc == AppRoutes.root || currentLoc == AppRoutes.onboarding;

      if (isSplashOrOnboarding) {
        if (isLoggedIn) return AppRoutes.dashboard;
        return null;
      }

      // 3. Rutas de Autenticación tradicional (Login y Registro)
      final isAuthRoute =
          currentLoc == AppRoutes.login || currentLoc == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return VerifyOtpScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
});