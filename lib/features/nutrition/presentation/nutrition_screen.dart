import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../data/nutrition_provider.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final water = ref.watch(waterProvider);
    final meals = ref.watch(todayMealsProvider);
    final totalCals = meals.fold<int>(0, (a, m) => a + m.calories);
    final protein = meals.fold<double>(0, (a, m) => a + m.protein);
    final carbs = meals.fold<double>(0, (a, m) => a + m.carbs);
    final fat = meals.fold<double>(0, (a, m) => a + m.fat);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Nutrición',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                VyroDesign.spaceL,
                VyroDesign.spaceM,
                VyroDesign.spaceL,
                VyroDesign.spaceM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hoy',
                    style: context.hero.copyWith(color: colors.onSurface),
                  ),
                  const SizedBox(height: VyroDesign.spaceS),
                  Text(
                    'Registra tu alimentación e hidratación. Datos guardados en tu dispositivo.',
                    style: context.bodyLarge.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Agua destacada
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: VyroCard(
                padding: EdgeInsets.zero,
                child: Stack(
                  children: [
                    Positioned(
                      top: -30,
                      right: -30,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.cyan.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(VyroDesign.spaceL),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.cyan,
                              borderRadius: BorderRadius.circular(
                                VyroDesign.radiusLg,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyan.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.water_drop_rounded,
                              color: VyroDesign.vyroWhite,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: VyroDesign.spaceL),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hidratación hoy',
                                  style: context.titleMedium.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: VyroDesign.spaceXs),
                                Text(
                                  '$water ml',
                                  style: context.displayLarge.copyWith(
                                    color: Colors.cyan,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              VyroButton(
                                style: VyroButtonStyle.outline,
                                width: 110,
                                child: const Text('+ 250 ml'),
                                onPressed: () =>
                                    ref.read(waterProvider.notifier).add(250),
                              ),
                              const SizedBox(height: VyroDesign.spaceM),
                              VyroButton(
                                style: VyroButtonStyle.outline,
                                width: 110,
                                child: const Text('+ 500 ml'),
                                onPressed: () =>
                                    ref.read(waterProvider.notifier).add(500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXl),
          ),

          // Calorías y macros
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: VyroSectionHeader(title: 'Macros de hoy'),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceM)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.95,
                crossAxisSpacing: VyroDesign.spaceM,
                mainAxisSpacing: VyroDesign.spaceM,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final items = [
                  VyroMetricPill(
                    label: 'Calorías',
                    value: '$totalCals kcal',
                    icon: Icons.local_fire_department_rounded,
                    color: Colors.orange,
                  ),
                  VyroMetricPill(
                    label: 'Agua',
                    value: '$water ml',
                    icon: Icons.water_drop_rounded,
                    color: Colors.cyan,
                  ),
                ];
                return items[index];
              }, childCount: 2),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXl),
          ),

          // Barra de progreso de macros
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _macroRow(context, 'Proteína', protein, Colors.blue),
                  const SizedBox(height: VyroDesign.spaceM),
                  _macroRow(context, 'Carbohidratos', carbs, Colors.amber),
                  const SizedBox(height: VyroDesign.spaceM),
                  _macroRow(context, 'Grasas', fat, Colors.pink),
                  const SizedBox(height: VyroDesign.spaceXl),
                ],
              ),
            ),
          ),

          // Comidas de hoy
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Comidas de hoy',
                      style: context.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  VyroButton(
                    style: VyroButtonStyle.ghost,
                    width: 100,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 18),
                        SizedBox(width: VyroDesign.spaceS),
                        Text('Agregar'),
                      ],
                    ),
                    onPressed: () => _showAddMeal(context, ref),
                  ),
                ],
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceM)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            sliver: meals.isEmpty
                ? SliverToBoxAdapter(
                    child: VyroEmptyState(
                      icon: Icons.restaurant_rounded,
                      title: 'Sin comidas registradas hoy',
                      message: 'Agrega tu primera comida para ver tus macros.',
                      actionLabel: 'Agregar comida',
                      onAction: () => _showAddMeal(context, ref),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final m = meals[i];
                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: VyroDesign.spaceM,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            VyroDesign.radiusLg,
                          ),
                          side: BorderSide(
                            color: colors.outlineVariant.withValues(alpha: 0.2),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(
                            VyroDesign.spaceM,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: colors.primaryContainer.withValues(
                              alpha: 0.4,
                            ),
                            child: Icon(
                              Icons.restaurant_rounded,
                              color: colors.primary,
                            ),
                          ),
                          title: Text(
                            m.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: VyroDesign.textLarge,
                            ),
                          ),
                          subtitle: Text(
                            '${m.mealType} • ${m.calories} kcal • P ${m.protein.toStringAsFixed(0)}g C ${m.carbs.toStringAsFixed(0)}g G ${m.fat.toStringAsFixed(0)}g',
                            style: context.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () =>
                                ref.read(mealLogProvider.notifier).remove(m.id),
                          ),
                        ),
                      );
                    }, childCount: meals.length),
                  ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMeal(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Agregar comida'),
      ),
    );
  }

  Widget _macroRow(
    BuildContext context,
    String label,
    double value,
    Color color,
  ) {
    final colors = Theme.of(context).colorScheme;
    return VyroCard(
      padding: const EdgeInsets.all(VyroDesign.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
                ),
                child: Icon(Icons.restaurant_rounded, color: color, size: 18),
              ),
              const SizedBox(width: VyroDesign.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: VyroDesign.textBody,
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceXs),
                    Text(
                      '${value.toStringAsFixed(0)} g registrados hoy',
                      style: context.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddMeal(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final fCtrl = TextEditingController();
    String mealType = 'Desayuno';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(VyroDesign.radiusXl),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            VyroDesign.spaceL,
            VyroDesign.spaceM,
            VyroDesign.spaceL,
            VyroDesign.spaceL + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(width: VyroDesign.spaceM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Agregar comida',
                                style: context.titleLarge.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: VyroDesign.spaceXs),
                              Text(
                                'Rellena los datos de tu comida',
                                style: context.bodySmall.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    DropdownButtonFormField<String>(
                      initialValue: mealType,
                      items: const ['Desayuno', 'Almuerzo', 'Cena', 'Merienda']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => mealType = v ?? mealType),
                      decoration: const InputDecoration(
                        labelText: 'Tipo de comida',
                        prefixIcon: Icon(Icons.restaurant_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        hintText: 'Ej. Avena con fruta',
                        prefixIcon: Icon(Icons.food_bank_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: calCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Calorías (kcal)',
                                  prefixIcon: Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: TextField(
                                controller: pCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Proteína (g)',
                                  prefixIcon: Icon(
                                    Icons.fitness_center_rounded,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: VyroDesign.spaceM),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: cCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Carbos (g)',
                                  prefixIcon: Icon(
                                    Icons.local_pizza_rounded,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: TextField(
                                controller: fCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Grasa (g)',
                                  prefixIcon: Icon(Icons.egg_rounded, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    VyroButton(
                      child: const Text('Guardar comida'),
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        final calories =
                            int.tryParse(calCtrl.text.trim()) ??
                            (calCtrl.text.trim().isEmpty ? 0 : -1);
                        final protein =
                            double.tryParse(pCtrl.text.replaceAll(',', '.')) ??
                            (pCtrl.text.trim().isEmpty ? 0 : -1);
                        final carbs =
                            double.tryParse(cCtrl.text.replaceAll(',', '.')) ??
                            (cCtrl.text.trim().isEmpty ? 0 : -1);
                        final fat =
                            double.tryParse(fCtrl.text.replaceAll(',', '.')) ??
                            (fCtrl.text.trim().isEmpty ? 0 : -1);
                        if (name.isEmpty ||
                            calories < 0 ||
                            protein < 0 ||
                            carbs < 0 ||
                            fat < 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Revisa el nombre y los valores nutricionales.',
                              ),
                            ),
                          );
                          return;
                        }
                        final now = DateTime.now();
                        final key =
                            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                        await ref
                            .read(mealLogProvider.notifier)
                            .add(
                              MealEntry(
                                id: 'm_${now.millisecondsSinceEpoch}',
                                dateKey: key,
                                mealType: mealType,
                                name: name,
                                calories: calories,
                                protein: protein,
                                carbs: carbs,
                                fat: fat,
                              ),
                            );
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      calCtrl.dispose();
      pCtrl.dispose();
      cCtrl.dispose();
      fCtrl.dispose();
    });
  }
}
