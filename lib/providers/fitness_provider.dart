import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout.dart';
import '../models/stats.dart';
import '../services/database_helper.dart';
import '../services/stats_service.dart';
import 'package:project_fitness_log/providers/goal_provider.dart';
import'package:project_fitness_log/providers/distributionProvider.dart';

///Liste des séances par utilisateur
final workoutListProvider = FutureProvider.family<List<Workout>, String>((ref, userId) async {
  final sqliteService = SQLiteService();
  final allWorkouts = await sqliteService.getWorkouts();
  return allWorkouts.where((w) => w.userId == userId).toList();
});

/// Statistiques globales par utilisateur
final workoutStatsProvider = FutureProvider.family<Stats, String>((ref, userId) async {
  final statsService = StatsService();
  return await statsService.calculateStats(userId: userId);
});

/// Statistiques hebdomadaires
final workoutWeeklyStatsProvider =
    FutureProvider.family<Stats, Map<String, dynamic>>((ref, params) async {
  final statsService = StatsService();
  final weekDate = params['weekDate'] as DateTime;
  final userId = params['userId'] as String;
  return await statsService.calculateWeeklyStats(weekDate, userId: userId);
});

/// StateNotifier pour ajouter une séance
class AddWorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  AddWorkoutNotifier(this.ref) : super(const AsyncValue.data(null));
  final Ref ref;
  Future<void> addWorkout(Workout workout, String userId) async {
    state = const AsyncValue.loading();
    try {
      final sqliteService = SQLiteService();
      final newWorkout = workout.copyWith(userId: userId);
      await sqliteService.createWorkout(newWorkout);
      // Invalider la liste pour rafraîchir
      ref.invalidate(workoutListProvider(userId));
      ref.invalidate(workoutStatsProvider(userId));
      ref.invalidate(goalProvider(userId));
      ref.invalidate(workoutDistributionProvider(userId));
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final addWorkoutProvider =
    StateNotifierProvider<AddWorkoutNotifier, AsyncValue<void>>((ref) {
  return AddWorkoutNotifier(ref);
});

/// StateNotifier pour modifier une séance
class UpdateWorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  UpdateWorkoutNotifier(this.ref) : super(const AsyncValue.data(null));
  final Ref ref;

  Future<void> updateWorkout(Workout workout) async {
    state = const AsyncValue.loading();
    try {
      final sqliteService = SQLiteService();
      await sqliteService.updateWorkout(workout);
      // Invalider la liste pour rafraîchir
      ref.invalidate(workoutListProvider(workout.userId!));
      ref.invalidate(workoutStatsProvider(workout.userId!));
      ref.invalidate(goalProvider(workout.userId!));
      ref.invalidate(workoutDistributionProvider(workout.userId!));
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final updateWorkoutProvider =
    StateNotifierProvider<UpdateWorkoutNotifier, AsyncValue<void>>((ref) {
  return UpdateWorkoutNotifier(ref);
});

/// StateNotifier pour supprimer une séance
class DeleteWorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  DeleteWorkoutNotifier(this.ref) : super(const AsyncValue.data(null));
  final Ref ref;

  Future<void> deleteWorkout(int id,String userId) async {
    state = const AsyncValue.loading();
    try {
      final sqliteService = SQLiteService();
      await sqliteService.deleteWorkout(id);
      // Invalider la liste pour rafraîchir
      ref.invalidate(workoutListProvider(userId));
      ref.invalidate(workoutStatsProvider(userId));
      ref.invalidate(goalProvider(userId));
      ref.invalidate(workoutDistributionProvider(userId));
      state = const AsyncValue.data(null);
      
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final deleteWorkoutProvider =
    StateNotifierProvider<DeleteWorkoutNotifier, AsyncValue<void>>((ref) {
  return DeleteWorkoutNotifier(ref);
});

/// StateNotifier pour dupliquer une séance
class DuplicateWorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  DuplicateWorkoutNotifier(this.ref) : super(const AsyncValue.data(null));
  final Ref ref;

  Future<void> duplicateWorkout(int id) async {
    state = const AsyncValue.loading();
    try {
      final sqliteService = SQLiteService();
      await sqliteService.duplicateWorkout(id);
      // Invalider la liste pour rafraîchir
      ref.invalidate(workoutListProvider);
      ref.invalidate(workoutStatsProvider);
      ref.invalidate(goalProvider);
      ref.invalidate(workoutDistributionProvider);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final duplicateWorkoutProvider =
    StateNotifierProvider<DuplicateWorkoutNotifier, AsyncValue<void>>((ref) {
  return DuplicateWorkoutNotifier(ref);
});

