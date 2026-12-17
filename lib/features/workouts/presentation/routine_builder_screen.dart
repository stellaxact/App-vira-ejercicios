import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/workout.dart';
import '../../../shared/models/exercise.dart';
import '../../exercises/data/exercise_seed.dart';
import '../data/custom_routines_provider.dart';

class RoutineBuilderScreen extends ConsumerStatefulWidget {
  const RoutineBuilderScreen({super.key, this.routine});
  final WorkoutRoutine? routine;

  @override
  ConsumerState<RoutineBuilderScreen> createState() =>
      _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends ConsumerState<RoutineBuilderScreen> {
  final _nameCtrl = TextEditingController();
  final List<RoutineExercise> _items = [];

  @override
  void initState() {
    super.initState();
    final routine = widget.routine;
    if (routine != null) {
      _nameCtrl.text = routine.name;
      _items.addAll(routine.exercises);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _addExercise() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _ExercisePickerSheet(),
    );
    if (!mounted || selected == null) return;
    setState(
      () => _items.add(
        RoutineExercise(
          exerciseId: selected,
          sets: 3,
          reps: 10,
          restSeconds: 60,
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ponle un nombre a la rutina.')),
      );
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un ejercicio.')),
      );
      return;
    }
    if (_items.any(
      (item) => item.sets < 1 || item.reps < 1 || item.restSeconds < 0,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cada ejercicio necesita series y repeticiones mayores a cero.',
          ),
        ),
      );
      return;
    }
    final selectedExercises = _items
        .map(
          (item) => kExerciseSeed
              .where((exercise) => exercise.id == item.exerciseId)
              .firstOrNull,
        )
        .whereType<Exercise>();
    final routine = WorkoutRoutine(
      id:
          widget.routine?.id ??
          'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description:
          widget.routine?.description ?? 'Rutina personalizada creada por ti.',
      goal: widget.routine?.goal ?? 'Personalizado',
      level: widget.routine?.level ?? 'Personalizado',
      durationMinutes: _estimatedMinutes,
      equipment: selectedExercises
          .map((exercise) => exercise.equipment)
          .toSet()
          .toList(),
      muscleGroups: selectedExercises
          .map((exercise) => exercise.muscleGroup)
          .toSet()
          .toList(),
      exercises: List.of(_items),
      isCustom: true,
    );
    await ref.read(customRoutinesProvider.notifier).save(routine);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Rutina guardada.')));
    Navigator.of(context).pop();
  }

  int get _estimatedMinutes => _items
      .fold<int>(
        0,
        (total, item) =>
            total +
            (item.sets * (item.reps * 3 + item.restSeconds) / 60).ceil(),
      )
      .clamp(10, 120);

  bool get _canSave => _nameCtrl.text.trim().isNotEmpty && _items.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'Crear rutina' : 'Editar rutina'),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: colors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 18,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: FilledButton.icon(
            onPressed: _canSave ? _save : null,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: Text(
              widget.routine == null ? 'Guardar mi rutina' : 'Guardar cambios',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, const Color(0xFF43C6AC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TU PLAN, A TU RITMO',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.routine == null
                            ? 'Diseña una rutina que te motive'
                            : 'Ajusta tu rutina a tu gusto',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_items.length} ejercicios · $_estimatedMinutes min aprox.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.fitness_center_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            '1. Ponle nombre',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nombre de tu rutina',
              hintText: 'Ej. Mi fuerza de lunes',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '2. Añade tus ejercicios',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          if (_items.isEmpty) ...[
            FilledButton.icon(
              onPressed: _addExercise,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Elegir ejercicios'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_items.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: .4),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.playlist_add_rounded,
                    size: 44,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tu rutina empieza con un ejercicio',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Busca por nombre, músculo o equipo y añade los movimientos que te gusten.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            for (int i = 0; i < _items.length; i++) _itemCard(i),
            OutlinedButton.icon(
              onPressed: _addExercise,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Añadir otro ejercicio'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _itemCard(int i) {
    final item = _items[i];
    final ex = kExerciseSeed.where((e) => e.id == item.exerciseId).firstOrNull;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ex?.name ?? item.exerciseId,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _items.removeAt(i)),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _numField(
                    'Series',
                    item.sets,
                    (v) => setState(() => _items[i] = item.copyWith(sets: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _numField(
                    'Reps',
                    item.reps,
                    (v) => setState(() => _items[i] = item.copyWith(reps: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _numField(
                    'Descanso(s)',
                    item.restSeconds,
                    (v) => setState(
                      () => _items[i] = item.copyWith(restSeconds: v),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _numField(String label, int value, ValueChanged<int> onChanged) {
    return TextFormField(
      initialValue: value.toString(),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: (v) => onChanged(int.tryParse(v) ?? value),
    );
  }
}

class _ExercisePickerSheet extends StatefulWidget {
  const _ExercisePickerSheet();

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = kExerciseSeed
        .where(
          (exercise) =>
              query.isEmpty ||
              exercise.name.toLowerCase().contains(query) ||
              exercise.muscleGroup.toLowerCase().contains(query) ||
              exercise.equipment.toLowerCase().contains(query),
        )
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Elige un ejercicio',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${kExerciseSeed.length} movimientos para armar tu sesi?n',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Buscar ejercicio, m?sculo o equipo',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'No encontramos ejercicios con esa b?squeda.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final exercise = filtered[index];
                        final colors = Theme.of(context).colorScheme;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.fitness_center_rounded,
                              color: colors.primary,
                            ),
                          ),
                          title: Text(
                            exercise.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${exercise.muscleGroup} ? ${exercise.equipment}',
                          ),
                          trailing: const Icon(
                            Icons.add_circle_outline_rounded,
                          ),
                          onTap: () => Navigator.pop(context, exercise.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
