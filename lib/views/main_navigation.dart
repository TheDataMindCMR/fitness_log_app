import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'package:project_fitness_log/views/home_page.dart';
import 'list_view.dart';
import 'package:project_fitness_log/services/csv_service.dart';
import 'package:project_fitness_log/providers/fitness_provider.dart';


class MainNavigation extends ConsumerStatefulWidget {
  final VoidCallback onThemeChanged;
  final bool isDarkMode;

  const MainNavigation({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _currentIndex = 0;
  

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider.notifier);
    final user=ref.watch(authProvider);

    String getInitial() {
      if (user?.displayName != null &&
          user!.displayName!.isNotEmpty) {
        return user!.displayName![0].toUpperCase();
      }
      if (user?.email != null && user!.email!.isNotEmpty) {
        return user!.email![0].toUpperCase();
      }
      return "?";
    }

    final List<Widget> _views = [
      HomeView(auth: auth),
      const WorkoutListView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Log",style: TextStyle(fontWeight: FontWeight.bold),),backgroundColor: Color(0xFF6366F1),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Exporter CSV',
            onPressed: () async {
              if (user == null) return;

              final workouts =
                  await ref.read(workoutListProvider(user.uid!).future);

              final path = await CSVService().exportWorkoutsToCSV(workouts);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('CSV exporté : $path')),
              );
            },
          ),
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeChanged,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CircleAvatar(
              child: Text(getInitial()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.signOut();
            },
          ),
        ],
      ),
      body: _views[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Liste'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF6366F1),
        onPressed: () {
          Navigator.pushNamed(context, '/add-workout');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
