import 'package:material_ui/material_ui.dart';

import '../models/routine.dart';
import '../services/firestore_service.dart';
import 'create_routine_screen.dart';
import 'session_form_screen.dart';

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({
    super.key,
    required this.userId,
    required this.firestoreService,
  });

  final String userId;
  final FirestoreService firestoreService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rutinas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreateRoutineScreen(
                userId: userId,
                firestoreService: firestoreService,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva rutina'),
      ),
      body: StreamBuilder<List<Routine>>(
        stream: firestoreService.watchRoutines(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Error al cargar rutinas.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final routines = snapshot.data ?? [];
          if (routines.isEmpty) {
            return const Center(
              child: Text('No hay rutinas aún. Crea la primera.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: routines.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final routine = routines[index];
              return Card(
                child: ListTile(
                  title: Text(routine.name),
                  subtitle: Text(
                    '${routine.exercises.length} ejercicios'
                    '${routine.description.isEmpty ? '' : ' · ${routine.description}'}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'session') {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SessionFormScreen(
                              userId: userId,
                              firestoreService: firestoreService,
                              initialRoutine: routine,
                            ),
                          ),
                        );
                      } else if (value == 'delete') {
                        await firestoreService.deleteRoutine(routine.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'session',
                        child: Text('Registrar sesión'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              routine.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (routine.description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(routine.description),
                            ],
                            const SizedBox(height: 12),
                            ...routine.exercises.map(
                              (e) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(e.name),
                                subtitle: Text(
                                  '${e.defaultSets}x${e.defaultReps}',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
