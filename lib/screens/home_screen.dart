import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/body_measurement.dart';
import '../models/user_profile.dart';
import '../models/workout_session.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'measurements_screen.dart';
import 'routines_screen.dart';
import 'session_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.authService,
    required this.firestoreService,
  });

  final User user;
  final AuthService authService;
  final FirestoreService firestoreService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserProfile? _profile;
  WorkoutSession? _latestSession;
  BodyMeasurement? _latestMeasurement;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    setState(() => _loading = true);
    final profile = await widget.authService.getProfile(widget.user.uid);
    final session =
        await widget.firestoreService.getLatestSession(widget.user.uid);
    final measurement =
        await widget.firestoreService.getLatestMeasurement(widget.user.uid);

    if (!mounted) return;
    setState(() {
      _profile = profile;
      _latestSession = session;
      _latestMeasurement = measurement;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final name = _profile?.name ?? widget.user.displayName ?? 'Atleta';

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTrack'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => widget.authService.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: _loading
            ? ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Hola, $name',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Objetivo: ${_profile?.goal ?? 'Definir objetivo'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  _SummaryCard(
                    title: 'Última sesión',
                    icon: Icons.fitness_center,
                    child: _latestSession == null
                        ? const Text('Aún no registraste entrenamientos.')
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _latestSession!.routineName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(dateFormat.format(_latestSession!.date)),
                              Text(
                                '${_latestSession!.exercises.length} ejercicios',
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SummaryCard(
                    title: 'Última medida',
                    icon: Icons.monitor_weight_outlined,
                    child: _latestMeasurement == null
                        ? const Text('Aún no registraste medidas corporales.')
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_latestMeasurement!.weightKg.toStringAsFixed(1)} kg',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                dateFormat.format(_latestMeasurement!.date),
                              ),
                              if (_latestMeasurement!.waistCm != null)
                                Text(
                                  'Cintura: ${_latestMeasurement!.waistCm!.toStringAsFixed(1)} cm',
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Accesos rápidos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _QuickAction(
                        icon: Icons.list_alt,
                        label: 'Rutinas',
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RoutinesScreen(
                                userId: widget.user.uid,
                                firestoreService: widget.firestoreService,
                              ),
                            ),
                          );
                          _loadSummary();
                        },
                      ),
                      _QuickAction(
                        icon: Icons.play_circle_outline,
                        label: 'Nueva sesión',
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SessionFormScreen(
                                userId: widget.user.uid,
                                firestoreService: widget.firestoreService,
                              ),
                            ),
                          );
                          _loadSummary();
                        },
                      ),
                      _QuickAction(
                        icon: Icons.straighten,
                        label: 'Medidas',
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MeasurementsScreen(
                                userId: widget.user.uid,
                                firestoreService: widget.firestoreService,
                              ),
                            ),
                          );
                          _loadSummary();
                        },
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: FilledButton.tonal(
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 6),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
