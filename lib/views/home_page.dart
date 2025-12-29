import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/fitness_provider.dart';
import '../widgets/chart_widget.dart';
import '../widgets/workout_card.dart';
import 'package:project_fitness_log/widgets/progress_bard.dart';
import 'package:project_fitness_log/providers/goal_provider.dart';
import 'package:project_fitness_log/providers/distributionProvider.dart';
import 'package:project_fitness_log/widgets/pie_chartwidget.dart';

class HomeView extends ConsumerWidget {
  final AuthProvider auth;

  const HomeView({super.key, required this.auth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    
    final user=ref.watch(authProvider);
    if (user == null || user.uid == null) {
      return const Center(
        child: Text('Utilisateur non authentifié'),
      );
    }
    final workoutsAsync = ref.watch(workoutListProvider(user.uid));
    final statsAsync = ref.watch(workoutStatsProvider(user.uid));
    final distributionAsync = ref.watch(workoutDistributionProvider(user.uid));
    final progressAsync=ref.watch(goalProvider(user!.uid));
    return RefreshIndicator( onRefresh: () async {
      ref.invalidate(workoutListProvider(user.uid!));
      ref.invalidate(workoutStatsProvider(user.uid!));
      },
      
      child:SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(5),
              child: Text(
                "Statistiques",
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: statsAsync.when(
                data: (stats) => _buildStatsCards(context, stats),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => Center(child: Text('Erreur: $error')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Text(
                "Barre de Progression",
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child:progressAsync.when(
                data:(progress)=>ProgressBar(progress: progress),
                loading: ()=>const CircularProgressIndicator(),
                error:(error,stack)=>Center(child: Text('Erreur: $error')
              ),
              
            )),
            
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                "Évolution hebdomadaire",
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: workoutsAsync.when(
                data: (workouts) => BarChartWidget(workouts: workouts, metric: 'calories'),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => Center(child: Text('Erreur: $error')),
              ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                "Répartition des activités",
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: distributionAsync.when(
                  data: (distribution) => PieChartWidget(data: distribution),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Center(child: Text('Erreur: $error')),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                "Séances récentes",
                style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: workoutsAsync.when(
                data: (workouts) {
                  final recentWorkouts = workouts.take(5).toList();
                  if (recentWorkouts.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text('Aucune séance enregistrée'),
                      ),
                    );
                  }
                  return Column(
                    children:
                        recentWorkouts.map((w) => WorkoutCard(workout: w)).toList(),
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => Center(child: Text('Erreur: $error')),
              ),
            ),
          ],
        ),
      )
    );
  }

  Widget _buildStatsCards(BuildContext context, stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(context, 'Calories', '${stats.totalCalories}', Icons.local_fire_department, Color(0xFFFF5722)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(context, 'Durée', '${stats.totalDuree} min', Icons.timer, Colors.green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(context, 'Séances', '${stats.nombreSeances}', Icons.fitness_center, Colors.blue),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold,color:color)),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
    
  }
}
