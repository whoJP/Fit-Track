import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/body_measurement.dart';
import '../services/firestore_service.dart';

class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({
    super.key,
    required this.userId,
    required this.firestoreService,
  });

  final String userId;
  final FirestoreService firestoreService;

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _waistController = TextEditingController();
  final _chestController = TextEditingController();
  final _armsController = TextEditingController();
  final _hipsController = TextEditingController();
  final _notesController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _weightController.dispose();
    _waistController.dispose();
    _chestController.dispose();
    _armsController.dispose();
    _hipsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _parseOptional(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed.replaceAll(',', '.'));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final measurement = BodyMeasurement(
        id: '',
        userId: widget.userId,
        date: DateTime.now(),
        weightKg: double.parse(
          _weightController.text.trim().replaceAll(',', '.'),
        ),
        waistCm: _parseOptional(_waistController.text),
        chestCm: _parseOptional(_chestController.text),
        armsCm: _parseOptional(_armsController.text),
        hipsCm: _parseOptional(_hipsController.text),
        notes: _notesController.text.trim(),
      );

      await widget.firestoreService.createMeasurement(measurement);

      _weightController.clear();
      _waistController.clear();
      _chestController.clear();
      _armsController.clear();
      _hipsController.clear();
      _notesController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medida registrada.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Medidas corporales')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Nuevo registro',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _weightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Peso (kg)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final parsed =
                        double.tryParse((value ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Ingresa un peso válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _waistController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cintura cm',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _chestController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Pecho cm',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _armsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Brazos cm',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _hipsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cadera cm',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar medida'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Historial',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<BodyMeasurement>>(
            stream: widget.firestoreService.watchMeasurements(widget.userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }

              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Text('Sin registros todavía.');
              }

              return Column(
                children: items
                    .map(
                      (item) => Card(
                        child: ListTile(
                          title: Text(
                            '${item.weightKg.toStringAsFixed(1)} kg',
                          ),
                          subtitle: Text(
                            [
                              dateFormat.format(item.date),
                              if (item.waistCm != null)
                                'Cintura ${item.waistCm!.toStringAsFixed(1)}',
                              if (item.chestCm != null)
                                'Pecho ${item.chestCm!.toStringAsFixed(1)}',
                              if (item.armsCm != null)
                                'Brazos ${item.armsCm!.toStringAsFixed(1)}',
                              if (item.hipsCm != null)
                                'Cadera ${item.hipsCm!.toStringAsFixed(1)}',
                            ].join(' · '),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
