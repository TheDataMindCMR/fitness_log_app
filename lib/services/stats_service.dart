import '../models/workout.dart';
import '../models/stats.dart';
import 'database_helper.dart';

/// Service pour les calculs statistiques
/// Utilise SQLiteService pour récupérer les données
class StatsService {
  final SQLiteService _sqliteService = SQLiteService();

  /// Calcule les statistiques agrégées pour une période donnée
  Future<Stats> calculateStats({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    List<Workout> workouts;
    
    if (startDate != null && endDate != null) {
      workouts = await _sqliteService.getWorkoutsByDateRange(
        startDate,
        endDate,
      );
    } else {
      workouts = await _sqliteService.getWorkouts();
    }
    if (userId != null) {
      workouts = workouts.where((w) => w.userId == userId).toList();
    }

    if (workouts.isEmpty) {
      return Stats.empty();
    }

    // Calculs totaux
    final totalCalories = workouts.fold<int>(
      0,
      (sum, workout) => sum + workout.calories,
    );
    final totalDuree = workouts.fold<int>(
      0,
      (sum, workout) => sum + workout.duration,
    );

    // Calculs par type de sport
    final caloriesParType = <String, int>{};
    final dureeParType = <String, int>{};

    for (final workout in workouts) {
      caloriesParType[workout.activityType] =
          (caloriesParType[workout.activityType] ?? 0) + workout.calories;
      dureeParType[workout.activityType] =
          (dureeParType[workout.activityType] ?? 0) + workout.duration;
    }

    // Calculer le nombre de semaines dans la période
    final firstDate = workouts.map((w) => w.date).reduce(
          (a, b) => a.isBefore(b) ? a : b,
        );
    final lastDate = workouts.map((w) => w.date).reduce(
          (a, b) => a.isAfter(b) ? a : b,
        );
    final daysDiff = lastDate.difference(firstDate).inDays;
    final numberOfWeeks = daysDiff > 0 ? (daysDiff / 7).ceil() : 1;

    // Moyennes hebdomadaires
    final moyenneCaloriesHebdo = totalCalories / numberOfWeeks;
    final moyenneDureeHebdo = totalDuree / numberOfWeeks;

    return Stats(
      totalCalories: totalCalories,
      totalDuree: totalDuree,
      moyenneCaloriesHebdo: moyenneCaloriesHebdo,
      moyenneDureeHebdo: moyenneDureeHebdo,
      nombreSeances: workouts.length,
      caloriesParType: caloriesParType,
      dureeParType: dureeParType,
    );
  }

  /// Agrégation par semaine
  Future<Stats> calculateWeeklyStats(DateTime weekDate, {String? userId}) async {
    var workouts = await _sqliteService.getWorkoutsByWeek(weekDate);
    if(userId!=null){
      workouts = workouts.where((w) => w.userId == userId).toList();
    }
    
    if (workouts.isEmpty) {
      return Stats.empty();
    }

    final totalCalories = workouts.fold<int>(
      0,
      (sum, workout) => sum + workout.calories,
    );
    final totalDuree = workouts.fold<int>(
      0,
      (sum, workout) => sum + workout.duration,
    );

    final caloriesParType = <String, int>{};
    final dureeParType = <String, int>{};

    for (final workout in workouts) {
      caloriesParType[workout.activityType] =
          (caloriesParType[workout.activityType] ?? 0) + workout.calories;
      dureeParType[workout.activityType] =
          (dureeParType[workout.activityType] ?? 0) + workout.duration;
    }

    return Stats(
      totalCalories: totalCalories,
      totalDuree: totalDuree,
      moyenneCaloriesHebdo: totalCalories.toDouble(),
      moyenneDureeHebdo: totalDuree.toDouble(),
      nombreSeances: workouts.length,
      caloriesParType: caloriesParType,
      dureeParType: dureeParType,
    );
  }

  /// Somme calories sur période
  Future<int> calculateTotalCalories({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    final stats = await calculateStats(
      startDate: startDate,
      endDate: endDate,
      userId: userId,
    );
    return stats.totalCalories;
  }

  /// Somme durée sur période
  Future<int> calculateTotalDuration({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    final stats = await calculateStats(
      startDate: startDate,
      endDate: endDate,
      userId: userId,
    );
    return stats.totalDuree;
  }

  /// Progression vers objectifs (pour usage futur)
  Future<Map<String, double>> getWorkoutProgress({
    int? targetCalories,
    int? targetDuration,
    String? userId,
  }) async {
    final stats = await calculateStats(userId: userId);
    final progress = <String, double>{};

    if (targetCalories != null && targetCalories > 0) {
      progress['calories'] =
          (stats.totalCalories / targetCalories * 100).clamp(0.0, 100.0);
    }

    if (targetDuration != null && targetDuration > 0) {
      progress['duration'] =
          (stats.totalDuree / targetDuration * 100).clamp(0.0, 100.0);
    }

    return progress;
  }
}

