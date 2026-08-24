// lib/src/features/dashboard/presentation/screens/home_dashboard_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../health/presentation/providers/step_counter_provider.dart';
import '../../../health/presentation/providers/water_tracker_provider.dart';

class HomeDashboardView extends ConsumerWidget {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Conexión con el Provider de pasos en tiempo real
    final stepState = ref.watch(stepCounterProvider);
    final int currentSteps = stepState.steps;
    const int targetSteps = 10000;
    final double stepProgress = (currentSteps / targetSteps).clamp(0.0, 1.0);

    // Distancia en tiempo real
    final String currentKm = stepState.kilometersFormatted;
    const double targetKm = 6.0;

    // Calorías en tiempo real
    final String currentCalories = stepState.caloriesFormatted;
    const int targetCalories = 500;

    // Tiempo Activo en tiempo real
    final int currentActiveMinutes = stepState.activeMinutes;
    const int targetActiveMinutes = 60;

    // Conexión con el Provider de agua
    final waterState = ref.watch(waterTrackerProvider);
    final bool isWaterGoalReached = waterState.consumedMl >= waterState.targetMl;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del Dashboard
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola de nuevo!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Resumen de tu actividad de hoy',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Card Principal: Progreso de Pasos del día
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.directions_walk,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Pasos diarios',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          stepState.pedestrianStatus.toUpperCase(),
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Si no hay permisos concedidos, muestra botón para activar
                  if (!stepState.isPermissionGranted) ...[
                    const Text(
                      'Concede permiso de actividad para contar tus pasos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(stepCounterProvider.notifier).activarPodometro();
                      },
                      icon: const Icon(Icons.security, size: 18),
                      label: const Text('Activar Podómetro'),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$currentSteps',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '/ $targetSteps pasos (${(stepProgress * 100).toInt()}%)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: stepProgress,
                        minHeight: 12,
                        backgroundColor:
                            theme.colorScheme.primary.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],

                  if (stepState.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      stepState.errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Grid de Métricas Secundarias
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [
              _MetricCard(
                title: 'Distancia',
                value: '$currentKm km',
                subtitle: 'Meta: ${targetKm.toStringAsFixed(1)} km',
                icon: Icons.straighten,
                accentColor: Colors.blueAccent,
              ),
              _MetricCard(
                title: 'Calorías',
                value: '$currentCalories kcal',
                subtitle: 'Meta: $targetCalories kcal',
                icon: Icons.local_fire_department,
                accentColor: Colors.orangeAccent,
              ),
              _MetricCard(
                title: 'Tiempo Activo',
                value: '$currentActiveMinutes min',
                subtitle: 'Meta: $targetActiveMinutes min',
                icon: Icons.timer_outlined,
                accentColor: Colors.purpleAccent,
              ),
              _MetricCard(
                title: 'Agua',
                value: '${waterState.consumedLitersFormatted} L',
                subtitle: isWaterGoalReached
                    ? '¡Meta alcanzada! 🎉'
                    : 'Meta: ${waterState.targetLitersFormatted} L (+250ml)',
                icon: isWaterGoalReached
                    ? Icons.water_drop
                    : Icons.water_drop_outlined,
                accentColor: isWaterGoalReached ? Colors.teal : Colors.cyan,
                onTap: isWaterGoalReached
                    ? null
                    : () {
                        ref.read(waterTrackerProvider.notifier).addWater(amountMl: 250);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('¡+250 ml de agua registrados! 💧'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Sección de métricas extra
          Text(
            'Estado General',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bedtime_outlined, color: Colors.indigo),
              ),
              title: const Text(
                'Sueño Anoche',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('7h 20m • Calidad buena'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Icon(icon, color: accentColor, size: 22),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: onTap == null && title == 'Agua'
                          ? Colors.teal.shade700
                          : Colors.grey.shade500,
                      fontWeight: onTap == null && title == 'Agua'
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}