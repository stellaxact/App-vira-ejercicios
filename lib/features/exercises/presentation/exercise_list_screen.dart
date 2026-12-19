import 'package:flutter/material.dart';
import '../../../shared/widgets/exercise_media.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/models/exercise.dart';
import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../data/exercise_seed.dart';
import 'exercise_detail_screen.dart';

final favoriteExercisesProvider =
    StateNotifierProvider<FavoriteExercisesNotifier, Set<String>>((ref) {
      final store = ref.watch(localStoreProvider);
      return FavoriteExercisesNotifier(store);
    });

class FavoriteExercisesNotifier extends StateNotifier<Set<String>> {
  FavoriteExercisesNotifier(this._store)
    : super(_store.readStringList(LocalStore.kFavoriteExercises).toSet());
  final LocalStore _store;

  Future<void> toggle(String id) async {
    final next = {...state};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
    await _store.saveStringList(LocalStore.kFavoriteExercises, next.toList());
  }
}

class ExerciseListScreen extends ConsumerStatefulWidget {
  const ExerciseListScreen({super.key, this.initialMuscle = 'Todos'});

  final String initialMuscle;

  @override
  ConsumerState<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends ConsumerState<ExerciseListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  late String _muscle = widget.initialMuscle;
  String _equipment = 'Todos';
  String _difficulty = 'Todos';

  static const muscles = [
    'Todos',
    'Pecho',
    'Espalda',
    'Brazos',
    'Piernas',
    'Hombros',
    'Bíceps',
    'Tríceps',
    'Abdomen',
    'Oblicuos',
    'Zona lumbar',
    'Cuádriceps',
    'Isquiotibiales',
    'Glúteos',
    'Pantorrillas',
    'Cardio',
  ];
  static const equipments = [
    'Todos',
    'Peso corporal',
    'Mancuernas',
    'Barra',
    'Bandas elásticas',
    'Máquinas',
    'Banco',
    'Barra de dominadas',
  ];
  static const difficulties = [
    'Todos',
    'Principiante',
    'Intermedio',
    'Avanzado',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesMuscle(Exercise exercise) {
    return switch (_muscle) {
      'Todos' => true,
      'Brazos' => const [
        'Bíceps',
        'Tríceps',
        'Antebrazos',
      ].contains(exercise.muscleGroup),
      'Piernas' => const [
        'Piernas',
        'Cuádriceps',
        'Isquiotibiales',
        'Pantorrillas',
      ].contains(exercise.muscleGroup),
      _ => exercise.muscleGroup == _muscle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favs = ref.watch(favoriteExercisesProvider);

    final items = kExerciseSeed.where((e) {
      final q = _query.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.muscleGroup.toLowerCase().contains(q);
      final matchesMuscle = _matchesMuscle(e);
      final matchesEquip = _equipment == 'Todos' || e.equipment == _equipment;
      final matchesDiff = _difficulty == 'Todos' || e.difficulty == _difficulty;
      return matchesQuery && matchesMuscle && matchesEquip && matchesDiff;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Biblioteca de ejercicios',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(
              VyroDesign.spaceL,
              VyroDesign.spaceM,
              VyroDesign.spaceL,
              VyroDesign.spaceM,
            ),
            child: VyroCard(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceM,
                vertical: VyroDesign.spaceS,
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: colors.primary, size: 22),
                  const SizedBox(width: VyroDesign.spaceM),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Buscar ejercicio...',
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: VyroDesign.textBody,
                        ),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: VyroDesign.textBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filtros horizontales
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              children: [
                _filterChip(
                  context,
                  'Músculo',
                  _muscle,
                  muscles,
                  Icons.accessibility_new,
                  (v) => setState(() => _muscle = v),
                ),
                const SizedBox(width: VyroDesign.spaceM),
                _filterChip(
                  context,
                  'Equipo',
                  _equipment,
                  equipments,
                  Icons.fitness_center,
                  (v) => setState(() => _equipment = v),
                ),
                const SizedBox(width: VyroDesign.spaceM),
                _filterChip(
                  context,
                  'Dificultad',
                  _difficulty,
                  difficulties,
                  Icons.signal_cellular_alt,
                  (v) => setState(() => _difficulty = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: VyroDesign.spaceM),

          // Resultado
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${items.length} ejercicio${items.length != 1 ? 's' : ''} encontrado${items.length != 1 ? 's' : ''}',
                style: context.caption.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: VyroDesign.spaceS),

          Expanded(
            child: items.isEmpty
                ? VyroEmptyState(
                    icon: Icons.fitness_center_rounded,
                    title: 'No se encontraron ejercicios',
                    message: 'Prueba cambiar los filtros o la búsqueda.',
                    actionLabel: 'Limpiar filtros',
                    onAction: () => setState(() {
                      _searchController.clear();
                      _query = '';
                      _muscle = 'Todos';
                      _equipment = 'Todos';
                      _difficulty = 'Todos';
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      VyroDesign.spaceL,
                      0,
                      VyroDesign.spaceL,
                      VyroDesign.spaceXxl,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: VyroDesign.spaceM),
                    itemBuilder: (context, i) {
                      final e = items[i];
                      final isFav = favs.contains(e.id);
                      final imageUrl = exerciseImageUrl(
                        e.id,
                        _exerciseImageFor(e),
                      );
                      return VyroCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExerciseDetailScreen(exercise: e),
                          ),
                        ),
                        padding: const EdgeInsets.all(VyroDesign.spaceM),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                VyroDesign.radiusMd,
                              ),
                              child: SizedBox(
                                width: 104,
                                height: 104,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    VyroNetworkImage(
                                      url: imageUrl,
                                      fallbackIcon: _iconForMuscle(
                                        e.muscleGroup,
                                      ),
                                      height: 104,
                                      borderRadius: 0,
                                    ),
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: IconButton(
                                        visualDensity: VisualDensity.compact,
                                        style: IconButton.styleFrom(
                                          backgroundColor: Colors.black54,
                                        ),
                                        icon: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        onPressed: () => ref
                                            .read(
                                              favoriteExercisesProvider
                                                  .notifier,
                                            )
                                            .toggle(e.id),
                                      ),
                                    ),
                                    Positioned(
                                      left: 7,
                                      bottom: 7,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: VyroDesign.textLarge,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: VyroDesign.spaceXs),
                                  Text(
                                    '${e.equipment} · ${e.type}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.bodySmall.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: VyroDesign.spaceS),
                                  Wrap(
                                    spacing: VyroDesign.spaceS,
                                    runSpacing: VyroDesign.spaceXs,
                                    children: [
                                      _ExerciseTag(label: e.muscleGroup),
                                      _ExerciseTag(label: e.difficulty),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    String title,
    String current,
    List<String> items,
    IconData icon,
    ValueChanged<String> onSelected,
  ) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = items.contains(current);
    return InkWell(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              VyroDesign.spaceL,
              VyroDesign.spaceM,
              VyroDesign.spaceL,
              VyroDesign.spaceL + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceM),
                Wrap(
                  spacing: VyroDesign.spaceM,
                  runSpacing: VyroDesign.spaceM,
                  children: [
                    for (final item in items)
                      VyroChip(
                        label: item,
                        selected: item == current,
                        onSelected: (v) {
                          setState(() => onSelected(item));
                          Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: VyroDesign.spaceM,
          vertical: VyroDesign.spaceM,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary.withValues(alpha: 0.15)
              : colors.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
          border: Border.all(
            color: isSelected ? colors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: VyroDesign.spaceS),
            Text(
              current,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isSelected ? colors.primary : colors.onSurface,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: VyroDesign.spaceS),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  String _exerciseImageFor(Exercise e) {
    return e.imageUrl ?? '';
  }

  IconData _iconForMuscle(String m) {
    return switch (m) {
      'Pecho' => Icons.fitness_center,
      'Espalda' => Icons.accessibility_new,
      'Hombros' => Icons.sports_martial_arts,
      'Bíceps' || 'Tríceps' => Icons.front_hand,
      'Abdomen' || 'Oblicuos' => Icons.grid_3x3,
      'Cuádriceps' ||
      'Isquiotibiales' ||
      'Glúteos' ||
      'Pantorrillas' => Icons.directions_run,
      'Cardio' => Icons.favorite,
      _ => Icons.self_improvement,
    };
  }
}

class _ExerciseTag extends StatelessWidget {
  const _ExerciseTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
