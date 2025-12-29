import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_utils.dart' as app_date_utils;

/// Carte d'affichage workout avec toutes les informations et actions
class WorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;

  const WorkoutCard({
    super.key,
    required this.workout,
    this.onEdit,
    this.onDelete,
    this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    //final sportColor = AppColors.getSportColor(workout.activityType);
    final sportColor = _getSportColor(workout.activityType);
    final sportIcon = _getSportIcon(workout.activityType);


    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec type de sport et date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: sportColor.withOpacity(0.1),
                      child: Icon(
                        sportIcon,
                        color: sportColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      workout.activityType,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                Text(
                  app_date_utils.DateUtils.formatDate(workout.date),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Informations principales
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                  context,
                  Icons.timer_outlined,Colors.green,
                  '${workout.duration}min',
                ),
                _buildInfoItem(
                  context,
                  Icons.local_fire_department_outlined,Color(0xFFFF5722),
                  '${workout.calories} kcal',
                ),
              ],
            ),
            // Notes si présentes
            if (workout.notes != null && workout.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.note_outlined,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        workout.notes!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Actions
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (onDuplicate != null)
                  TextButton.icon(
                    onPressed: onDuplicate,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text(''),
                  ),
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Modifier'),
                  ),
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Supprimer'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
IconData _getSportIcon(String activityType) {
  switch (activityType.toLowerCase()) {
    case 'cardio':
      return Icons.favorite;
    case 'musculation':
      return Icons.fitness_center;
    case 'marche':
      return Icons.directions_walk;
    case 'course':
      return Icons.directions_run;
    case 'yoga':
      return Icons.self_improvement;
    default:
      return Icons.sports;
  }
}

Color _getSportColor(String activityType) {
  switch (activityType.toLowerCase()) {
    case 'cardio':
      return Colors.red;
    case 'musculation':
      return Colors.blue;
    case 'marche':
      return Colors.green;
    case 'course':
      return Colors.orange;
    case 'yoga':
      return Colors.purple;
    default:
      return Colors.grey;
  }
}


