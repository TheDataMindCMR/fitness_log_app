import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project_fitness_log/services/location_services.dart';
import '../models/workout.dart';
import '../providers/fitness_provider.dart';
import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

/// Formulaire d'ajout/modification workout
class AddWorkoutView extends ConsumerStatefulWidget {
  final Workout? workout; // Si fourni, mode édition

  const AddWorkoutView({super.key, this.workout});

  @override
  ConsumerState<AddWorkoutView> createState() => _AddWorkoutViewState();
}

class _AddWorkoutViewState extends ConsumerState<AddWorkoutView> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedTypeSport;
  late TextEditingController _dureeController;
  late TextEditingController _caloriesController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    final workout = widget.workout;
    _selectedTypeSport = workout?.activityType ?? AppConstants.activiType.first;
    _dureeController = TextEditingController(
      text: workout?.duration.toString() ?? '',
    );
    _caloriesController = TextEditingController(
      text: workout?.calories.toString() ?? '',
    );
    _notesController = TextEditingController(
      text: workout?.notes ?? '',
    );
    _selectedDate = workout?.date ?? DateTime.now();
    _latitude = workout?.latitude;
    _longitude = workout?.longitude;
  }

  @override
  void dispose() {
    _dureeController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.workout != null;
    final user = ref.watch(authProvider);
    if (user == null || user.uid == null) {
      return const Center(
        child: Text('Utilisateur non authentifié'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier la séance' : 'Ajouter une séance'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Sélecteur de type de sport
            DropdownButtonFormField<String>(
              value: _selectedTypeSport,
              decoration: const InputDecoration(
                labelText: 'Type de sport *',
                border: OutlineInputBorder(),
              ),
              items: AppConstants.activiType.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedTypeSport = value;
                    if (_caloriesController.text.isEmpty) {
                      final defaultCalories =
                          AppConstants.defaultCaloriesPerMinute[value] ?? 5;
                      final duree = int.tryParse(_dureeController.text) ?? 30;
                      _caloriesController.text =
                          (defaultCalories * duree).toString();
                    }
                  });
                }
              },
              validator: (value) =>
                  value == null || value.isEmpty ? 'Veuillez sélectionner un type de sport' : null,
            ),
            const SizedBox(height: 16),
            // Champ durée
            TextFormField(
              controller: _dureeController,
              decoration: const InputDecoration(
                labelText: 'Durée (minutes) *',
                border: OutlineInputBorder(),
                helperText: 'Durée de la séance en minutes',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Veuillez entrer une durée';
                final duree = int.tryParse(value);
                if (duree == null || duree <= 0) return 'Veuillez entrer une durée valide';
                return null;
              },
              onChanged: (value) {
                final duree = int.tryParse(value);
                if (duree != null && _caloriesController.text.isEmpty) {
                  final defaultCalories =
                      AppConstants.defaultCaloriesPerMinute[_selectedTypeSport] ?? 5;
                  _caloriesController.text = (defaultCalories * duree).toString();
                }
              },
            ),
            const SizedBox(height: 16),
            // Champ calories
            TextFormField(
              controller: _caloriesController,
              decoration: const InputDecoration(
                labelText: 'Calories brûlées *',
                border: OutlineInputBorder(),
                helperText: 'Estimation des calories brûlées',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Veuillez entrer un nombre de calories';
                final calories = int.tryParse(value);
                if (calories == null || calories <= 0) return 'Veuillez entrer un nombre de calories valide';
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Date picker
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Champ notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optionnel)',
                border: OutlineInputBorder(),
                helperText: 'Ajoutez des notes sur votre séance',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Bouton optionnel récupérer la position
            TextButton.icon(
              onPressed: () async {
                final loc = await LocationService().getCurrentLocation();
                if (loc != null) {
                  setState(() {
                    _latitude = loc.latitude;
                    _longitude = loc.longitude;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Position récupérée ! Lat:${loc.latitude}, Lon:${loc.longitude}',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Récupérer ma position'),
            ),
            const SizedBox(height: 16),
            // Boutons Annuler / Ajouter
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _saveWorkout(user.uid),
                    child: Text(isEditing ? 'Enregistrer' : 'Ajouter'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _saveWorkout(String userId) async {
    if (_formKey.currentState!.validate()) {
      final location = await LocationService().getCurrentLocation();
      final workout = Workout(
        id: widget.workout?.id,
        userId: userId,
        activityType: _selectedTypeSport,
        duration: int.parse(_dureeController.text),
        calories: int.parse(_caloriesController.text),
        date: _selectedDate,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        latitude: _latitude ?? location?.latitude,
        longitude: _longitude ?? location?.longitude,
      );

      if (widget.workout != null) {
        // Mode édition
        ref.read(updateWorkoutProvider.notifier).updateWorkout(workout);
      } else {
        // Mode ajout
        ref.read(addWorkoutProvider.notifier).addWorkout(workout, userId);
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.workout != null ? 'Séance modifiée' : 'Séance ajoutée'),
        ),
      );
    }
  }
}
