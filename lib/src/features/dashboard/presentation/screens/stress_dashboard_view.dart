// lib/src/features/dashboard/presentation/screens/stress_dashboard_view.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../health/presentation/providers/stress_provider.dart';

class StressDashboardView extends ConsumerStatefulWidget {
  const StressDashboardView({super.key});

  @override
  ConsumerState<StressDashboardView> createState() => _StressDashboardViewState();
}

class _StressDashboardViewState extends ConsumerState<StressDashboardView> {
  bool _isBreathing = false;
  int _breathingSecondsLeft = 120;
  Timer? _breathingTimer;

  void _startBreathingSession() {
    setState(() {
      _isBreathing = true;
      _breathingSecondsLeft = 120;
    });

    _breathingTimer?.cancel();
    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_breathingSecondsLeft > 0) {
        setState(() {
          _breathingSecondsLeft--;
        });
      } else {
        _stopBreathingSession(completed: true);
      }
    });
  }

  void _stopBreathingSession({bool completed = false}) {
    _breathingTimer?.cancel();
    setState(() {
      _isBreathing = false;
    });

    if (completed) {
      ref.read(stressProvider.notifier).reduceStress(15);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Sesión completada! Tu nivel de estrés ha bajado -15 pts 🧘'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _breathingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stressState = ref.watch(stressProvider);

    final int stressLevel = stressState.level;
    final String stressStatus = stressState.status;
    final Color statusColor = stressState.statusColor;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Medidor de Estrés',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Seguimiento y regulación de tu carga emocional',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),

          // Card Principal: Indicador Circular
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 28.0,
                horizontal: 20.0,
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: CircularProgressIndicator(
                          value: stressLevel / 100,
                          strokeWidth: 14,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            statusColor,
                          ),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$stressLevel',
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '/ 100',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      stressStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    stressState.statusMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Card: Respiración Guiada con Timer Reactivo
          Card(
            color: theme.colorScheme.primaryContainer,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.air, color: Colors.white, size: 24),
              ),
              title: Text(
                _isBreathing
                    ? 'Respirando... (${_breathingSecondsLeft}s)'
                    : 'Respiración guiada (2 min)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              subtitle: Text(
                _isBreathing
                    ? 'Inhala profundamente... Exhala despacio'
                    : 'Reduce rápidamente tu frecuencia cardíaca',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.8,
                  ),
                ),
              ),
              trailing: ElevatedButton(
                onPressed: _isBreathing
                    ? () => _stopBreathingSession(completed: false)
                    : _startBreathingSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isBreathing
                      ? Colors.red.shade400
                      : theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(_isBreathing ? 'Detener' : 'Iniciar'),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Tendencia Semanal Dinámica
          Text(
            'Tendencia de esta semana',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
                  final level = stressState.weeklyLevels[index];
                  final color = level < 0.4
                      ? Colors.green
                      : (level < 0.7 ? Colors.orangeAccent : Colors.redAccent);

                  return _DayBar(
                    day: days[index],
                    level: level,
                    color: color,
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Desencadenantes Interactivos
          Text(
            'Principales desencadenantes',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TriggerChip(
                label: 'Carga de trabajo',
                icon: Icons.work_outline,
                isSelected: stressState.activeTriggers.contains('Carga de trabajo'),
                onTap: () => ref
                    .read(stressProvider.notifier)
                    .toggleTrigger('Carga de trabajo'),
              ),
              _TriggerChip(
                label: 'Poco sueño',
                icon: Icons.bedtime_outlined,
                isSelected: stressState.activeTriggers.contains('Poco sueño'),
                onTap: () => ref
                    .read(stressProvider.notifier)
                    .toggleTrigger('Poco sueño'),
              ),
              _TriggerChip(
                label: 'Sedentarismo',
                icon: Icons.event_seat_outlined,
                isSelected: stressState.activeTriggers.contains('Sedentarismo'),
                onTap: () => ref
                    .read(stressProvider.notifier)
                    .toggleTrigger('Sedentarismo'),
              ),
              _TriggerChip(
                label: 'Pantalla excesiva',
                icon: Icons.devices_outlined,
                isSelected: stressState.activeTriggers.contains('Pantalla excesiva'),
                onTap: () => ref
                    .read(stressProvider.notifier)
                    .toggleTrigger('Pantalla excesiva'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  final String day;
  final double level;
  final Color color;

  const _DayBar({
    required this.day,
    required this.level,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 80 * level,
          width: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TriggerChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TriggerChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected ? Colors.white : Colors.grey.shade700,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade800,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selectedColor: theme.colorScheme.primary,
      backgroundColor: Colors.grey.shade100,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onSelected: (_) => onTap(),
    );
  }
}