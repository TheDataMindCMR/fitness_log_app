import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_helper.dart';

final workoutDistributionProvider =
    FutureProvider.family<Map<String, double>, String>((ref, userId) async {
  final db = await SQLiteService().database;

  // Récupérer la somme des calories par type d'activité
  final result = await db.rawQuery('''
    SELECT activityType, SUM(calories) as total
    FROM workouts
    WHERE userId = ?
    GROUP BY activityType
  ''', [userId]);

  final Map<String, double> distribution = {};
  for (var row in result) {
    print(row);
    final type = row['activityType'] as String? ?? 'Inconnu';
    final total = (row['total'] as num?)?.toDouble() ?? 0.0;
    if (total > 0){
      distribution[type] = total;
    }
  }
  return distribution;
});
