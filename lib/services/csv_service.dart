import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../models/workout.dart';

class CSVService {
  Future<String> exportWorkoutsToCSV(List<Workout> workouts) async {
    List<List<dynamic>> rows = [
      ['Date', 'Sport', 'Durée (min)', 'Calories', 'Notes', 'Latitude', 'Longitude']
    ];

    for (var w in workouts) {
      rows.add([
        w.date.toIso8601String(),
        w.activityType,
        w.duration,
        w.calories,
        w.notes ?? '',
        w.latitude ?? '',
        w.longitude ?? '',
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/workouts_export.csv';
    final file = File(path);
    await file.writeAsString(csv);

    return path;
  }
}
