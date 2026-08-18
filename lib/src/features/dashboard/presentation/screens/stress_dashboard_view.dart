import 'package:flutter/material.dart';

class StressDashboardView extends StatelessWidget {
  const StressDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Valores mock de diseño (se conectarán al provider cuando implementes la lógica)
    const int stressLevel = 42; // Nivel de 0 a 100
    const String stressStatus = 'Estrés Moderado';
    const Color statusColor = Colors.orangeAccent;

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

          // Card Principal: Indicador Circular de Nivel de Estrés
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
                          valueColor: const AlwaysStoppedAnimation<Color>(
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
                  Container(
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
                      style: const TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tu nivel está dentro de un rango manejable. Una breve pausa te vendría bien.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Botón de Acción Rápida: Ejercicio de Respiración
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
                'Respiración guiada (2 min)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              subtitle: Text(
                'Reduce rápidamente tu frecuencia cardíaca',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.8,
                  ),
                ),
              ),
              trailing: ElevatedButton(
                onPressed: () {
                  // Acción a conectar en el futuro
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Iniciar'),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Tendencia Semanal (Mockup Visual)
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
                children: const [
                  _DayBar(day: 'Lun', level: 0.3, color: Colors.green),
                  _DayBar(day: 'Mar', level: 0.6, color: Colors.orangeAccent),
                  _DayBar(day: 'Mié', level: 0.8, color: Colors.redAccent),
                  _DayBar(day: 'Jue', level: 0.4, color: Colors.orangeAccent),
                  _DayBar(day: 'Vie', level: 0.2, color: Colors.green),
                  _DayBar(day: 'Sáb', level: 0.1, color: Colors.green),
                  _DayBar(day: 'Dom', level: 0.3, color: Colors.green),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Factores Comunes de Estrés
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
            children: const [
              _TriggerChip(label: 'Carga de trabajo', icon: Icons.work_outline),
              _TriggerChip(label: 'Poco sueño', icon: Icons.bedtime_outlined),
              _TriggerChip(
                label: 'Sedentarismo',
                icon: Icons.event_seat_outlined,
              ),
              _TriggerChip(
                label: 'Pantalla excesiva',
                icon: Icons.devices_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget auxiliar para las barras del historial semanal
class _DayBar extends StatelessWidget {
  final String day;
  final double level; // 0.0 a 1.0
  final Color color;

  const _DayBar({required this.day, required this.level, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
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

/// Widget auxiliar para los chips de desencadenantes
class _TriggerChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _TriggerChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.grey.shade700),
      label: Text(label),
      backgroundColor: Colors.grey.shade100,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
