import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_helper.dart';
final goalProvider = FutureProvider.family<double, String>((ref, userId) async {
  final db= await SQLiteService().database;
  final goalRes=await db.query(
    'user_goals',
    where: 'userId = ?',
    whereArgs: [userId],
  );
  if (goalRes.isEmpty) return 0.0;
  final target = (goalRes.first['target'] as num?)?.toDouble() ?? 0.0;
  final workouts=await db.rawQuery(
    'SELECT SUM(calories) as total FROM workouts WHERE userId = ?',
    [userId],
  );
  final total = (workouts.first['total'] as num?)?.toDouble() ?? 0.0;
  if (target == 0.0) return 0.0;

  return (total/target).clamp(0.0, 1.0);
});