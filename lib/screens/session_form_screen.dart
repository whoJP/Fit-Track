import 'package:material_ui/material_ui.dart';

import '../models/routine.dart';
import '../models/workout_session.dart';
import '../services/firestore_service.dart';

class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({
    super.key,
    required this.userId,
    required this.firestoreService,
    this.initialRoutine,
  });

  final String userId;
  final FirestoreService firestoreService;
  final Routine? initialRoutine;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  List<Routine> _routines = [];
  Routine? _selectedRoutine;
  final List<_ExerciseSessionDraft> _drafts = [];
  final _notesController = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final routines = await widget.firestoreService.getRoutines(widget.userId);
    if (!mounted) return;

    setState(() {
      _routines = routines;
      _selectedRoutine = widget.initialRoutine ??
          (routines.isNotEmpty ? routines.first : null);
      _loading = false;
    });

    if (_selectedRoutine != null) {
      _applyRoutine(_selectedRoutine!);
    }
  }

  void _applyRoutine(Routine routine) {
    for (final draft in _drafts) {
      draft.dispose();
    }
    _drafts
      ..clear()
      ..addAll(
        routine.exercises.map(
          (exercise) => _ExerciseSessionDraft(
            name: exercise.name,
            sets: List.generate(
              exercise.defaultSets,
              (_) => _SetDraft(reps: exercise.defaultReps),
            ),
          ),
        ),
      );
    setState(() {});
  }

  Future<void> _save() async {
    if (_selectedRoutine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una rutina.')),
      );
      return;
    }
    if (_drafts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La rutina no tiene ejercicios.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final session = WorkoutSession(
        id: '',
        userId: widget.userId,
        routineId: _selectedRoutine!.id,
        routineName: _selectedRoutine!.name,
        date: DateTime.now(),
        notes: _notesController.text.trim(),
        exercises: _drafts
            .map(
              (draft) => SessionExercise(
                name: draft.name,
                sets: draft.sets
                    .map(
                      (set) => SessionSet(
                        reps: int.tryParse(set.repsController.text) ?? 0,
                        weightKg:
                            double.tryParse(set.weightController.text) ?? 0,
                      ),
                    )
                    .toList(),
              ),
            )
            .toList(),
      );

      await widget.firestoreService.createSession(session);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la sesión: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    for (final draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar sesión')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _routines.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Primero crea una rutina para registrar una sesión.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<Routine>(
                      // ignore: deprecated_member_use
                      value: _selectedRoutine,
                      decoration: const InputDecoration(
                        labelText: 'Rutina',
                        border: OutlineInputBorder(),
                      ),
                      items: _routines
                          .map(
                            (routine) => DropdownMenuItem(
                              value: routine,
                              child: Text(routine.name),
                            ),
                          )
                          .toList(),
                      onChanged: (routine) {
                        if (routine == null) return;
                        setState(() => _selectedRoutine = routine);
                        _applyRoutine(routine);
                      },
                    ),
                    const SizedBox(height: 16),
                    ..._drafts.map((draft) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                draft.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...List.generate(draft.sets.length, (index) {
                                final set = draft.sets[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 56,
                                        child: Text('Serie ${index + 1}'),
                                      ),
                                      Expanded(
                                        child: TextField(
                                          controller: set.repsController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'Reps',
                                            border: OutlineInputBorder(),
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: set.weightController,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          decoration: const InputDecoration(
                                            labelText: 'Peso kg',
                                            border: OutlineInputBorder(),
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    draft.sets.add(
                                      _SetDraft(
                                        reps: int.tryParse(
                                              draft.sets.last.repsController
                                                  .text,
                                            ) ??
                                            10,
                                      ),
                                    );
                                  });
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Agregar serie'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar sesión'),
                    ),
                  ],
                ),
    );
  }
}

class _ExerciseSessionDraft {
  _ExerciseSessionDraft({
    required this.name,
    required this.sets,
  });

  final String name;
  final List<_SetDraft> sets;

  void dispose() {
    for (final set in sets) {
      set.dispose();
    }
  }
}

class _SetDraft {
  _SetDraft({required int reps, double weight = 0})
      : repsController = TextEditingController(text: '$reps'),
        weightController = TextEditingController(
          text: weight == 0 ? '' : weight.toString(),
        );

  final TextEditingController repsController;
  final TextEditingController weightController;

  void dispose() {
    repsController.dispose();
    weightController.dispose();
  }
}
