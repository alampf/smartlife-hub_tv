import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Importa tus proveedores de Supabase
import '../../features/core/network/supabase_provider.dart';

// Importa tus pantallas
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  // Escuchamos el estado de autenticación de Supabase de manera reactiva.
  // Esto hace que cada vez que el usuario se loguee o desloguee, GoRouter re-evalúe la ruta.
  final authStateAsync = ref.watch(authStateChangesProvider);

  return GoRouter(
    initialLocation: AppRoutes.root,
    redirect: (context, state) {
      // Obtenemos la sesión actual de Supabase
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedIn = session != null;

      // Rutas actuales del enrutador
      final currentLoc = state.matchedLocation;

      // Agrupamos las rutas que pertenecen al flujo de autenticación (públicas)
      final isAuthRoute = currentLoc == AppRoutes.login ||
          currentLoc == AppRoutes.register ||
          currentLoc == AppRoutes.forgotPassword;

      // 1. Manejo del Splash y Onboarding (Flujo inicial)
      // Si el usuario está en el Splash o en Onboarding, dejamos que la pantalla
      // decida mediante su propia lógica cuándo navegar al Login o al Dashboard.
      if (currentLoc == AppRoutes.root || currentLoc == AppRoutes.onboarding) {
        return null;
      }

      // 2. Si NO está logueado e intenta ir a una pantalla protegida (como el Dashboard)
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      // 3. Si SÍ está logueado e intenta acceder a pantallas de Auth (Login, Registro, etc.)
      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      // De lo contrario, continúa la navegación normal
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
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
});