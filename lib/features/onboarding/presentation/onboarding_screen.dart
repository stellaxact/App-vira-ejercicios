import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_system.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/models/user_profile.dart';
import '../../profile/data/profile_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _step = 0;
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _goal = 'Ganar masa muscular';
  String _level = 'Principiante';
  String _location = 'Casa';
  final Set<String> _equipment = {'Peso corporal'};
  int _days = 3;
  int _minutes = 30;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _name.text = profile.name;
    _age.text = profile.age?.toString() ?? '';
    _height.text = profile.heightCm?.toString() ?? '';
    _weight.text = profile.weightKg?.toString() ?? '';
    if (_goals.contains(profile.goal)) _goal = profile.goal;
    if (_levels.contains(profile.level)) _level = profile.level;
    if (_locations.contains(profile.location)) _location = profile.location;
    _equipment
      ..clear()
      ..addAll(profile.equipment.where(_equipOptions.contains));
    if (_equipment.isEmpty) _equipment.add('Peso corporal');
    _days = profile.daysPerWeek.clamp(1, 7);
    _minutes = profile.minutesPerSession;
  }

  final _goals = const [
    'Ganar masa muscular',
    'Perder grasa corporal',
    'Aumentar fuerza',
    'Mejorar resistencia',
    'Mejorar condición física',
    'Mantener mi estado físico',
  ];
  final _levels = const ['Principiante', 'Intermedio', 'Avanzado'];
  final _locations = const ['Casa', 'Gimnasio', 'Ambos', 'Aire libre'];
  final _equipOptions = const [
    'Peso corporal',
    'Mancuernas',
    'Barra',
    'Discos',
    'Banco',
    'Bandas elásticas',
    'Barra de dominadas',
    'Kettlebell',
    'Máquinas',
    'Cuerda',
  ];

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      final ageText = _age.text.trim();
      final heightText = _height.text.trim();
      final weightText = _weight.text.trim();
      final age = int.tryParse(ageText);
      final height = double.tryParse(heightText.replaceAll(',', '.'));
      final weight = double.tryParse(weightText.replaceAll(',', '.'));
      if ((ageText.isNotEmpty && (age == null || age < 1 || age > 120)) ||
          (heightText.isNotEmpty &&
              (height == null || height <= 0 || height > 250)) ||
          (weightText.isNotEmpty &&
              (weight == null || weight <= 0 || weight > 500))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Revisa edad, estatura y peso.')),
        );
        return;
      }
    }
    if (_step < 4) {
      setState(() => _step++);
      _page.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
    _page.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    final profile = UserProfile(
      name: _name.text.trim(),
      age: int.tryParse(_age.text.trim()),
      heightCm: double.tryParse(_height.text.trim().replaceAll(',', '.')),
      weightKg: double.tryParse(_weight.text.trim().replaceAll(',', '.')),
      goal: _goal,
      level: _level,
      location: _location,
      equipment: _equipment.toList(),
      daysPerWeek: _days,
      minutesPerSession: _minutes,
    );
    await ref.read(userProfileProvider.notifier).save(profile);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(AppConstants.prefOnboardingSeen, true);
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? VyroDesign.vyroBlack : const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // Barra de progreso
            Padding(
              padding: const EdgeInsets.fromLTRB(
                VyroDesign.spaceL,
                VyroDesign.spaceM,
                VyroDesign.spaceL,
                VyroDesign.spaceM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Configura tu VYRO',
                        style: context.titleLarge.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Paso ${_step + 1} de 5',
                        style: context.caption.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VyroDesign.spaceM),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / 5,
                      minHeight: 6,
                      backgroundColor: colors.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Paso 1: Datos básicos
                  _stepPage(
                    context,
                    title: '¿Cómo te llamas?',
                    subtitle:
                        'Queremos conocerte para personalizar tu experiencia.',
                    children: [
                      _inputField(
                        controller: _name,
                        label: 'Nombre completo',
                        hint: 'Ej. María García',
                      ),
                      const SizedBox(height: VyroDesign.spaceL),
                      _inputField(
                        controller: _age,
                        label: 'Edad',
                        hint: '25',
                        keyboard: TextInputType.number,
                      ),
                      const SizedBox(height: VyroDesign.spaceL),
                      _inputField(
                        controller: _height,
                        label: 'Altura (cm)',
                        hint: '170',
                        keyboard: TextInputType.number,
                      ),
                      const SizedBox(height: VyroDesign.spaceL),
                      _inputField(
                        controller: _weight,
                        label: 'Peso (kg)',
                        hint: '70',
                        keyboard: TextInputType.number,
                      ),
                    ],
                  ),
                  // Paso 2: Objetivo y nivel
                  _stepPage(
                    context,
                    title: '¿Qué quieres lograr?',
                    subtitle: 'Esto adapta tus rutinas y seguimiento.',
                    children: [
                      Text(
                        'Objetivo principal',
                        style: context.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceM),
                      ..._goals.map(
                        (g) => VyroChip(
                          label: g,
                          selected: _goal == g,
                          onSelected: (v) => setState(() => _goal = g),
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceXxl),
                      Text(
                        'Nivel de experiencia',
                        style: context.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceM),
                      ..._levels.map(
                        (l) => VyroChip(
                          label: l,
                          selected: _level == l,
                          onSelected: (v) => setState(() => _level = l),
                        ),
                      ),
                    ],
                  ),
                  // Paso 3: Lugar y equipamiento
                  _stepPage(
                    context,
                    title: '¿Dónde entrenas?',
                    subtitle: 'Esto filtra los ejercicios compatibles contigo.',
                    children: [
                      ..._locations.map(
                        (l) => VyroChip(
                          label: l,
                          icon: _locationIcon(l),
                          selected: _location == l,
                          onSelected: (v) {
                            setState(() {
                              _location = l;
                              if (l == 'Gimnasio') {
                                _equipment
                                  ..clear()
                                  ..addAll([
                                    'Mancuernas',
                                    'Barra',
                                    'Discos',
                                    'Banco',
                                    'Máquinas',
                                    'Poleas',
                                    'Barra de dominadas',
                                  ]);
                              } else if (l == 'Aire libre') {
                                _equipment
                                  ..clear()
                                  ..add('Peso corporal');
                              } else if (l == 'Casa') {
                                _equipment
                                  ..clear()
                                  ..add('Peso corporal');
                              } else {
                                _equipment
                                  ..clear()
                                  ..addAll(['Peso corporal', 'Mancuernas']);
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceXxl),
                      if (_location != 'Gimnasio') ...[
                        Text(
                          'Equipamiento disponible',
                          style: context.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceM),
                        Wrap(
                          spacing: VyroDesign.spaceM,
                          runSpacing: VyroDesign.spaceM,
                          children: [
                            for (final e in _equipOptions)
                              VyroChip(
                                label: e,
                                selected: _equipment.contains(e),
                                onSelected: (v) {
                                  setState(() {
                                    if (v) {
                                      _equipment.add(e);
                                    } else {
                                      _equipment.remove(e);
                                      if (_equipment.isEmpty) {
                                        _equipment.add('Peso corporal');
                                      }
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(VyroDesign.spaceL),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: BorderRadius.circular(
                              VyroDesign.radiusLg,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: colors.primary,
                              ),
                              const SizedBox(width: VyroDesign.spaceM),
                              Expanded(
                                child: Text(
                                  'Entrenas en gimnasio: asumimos acceso a equipamiento estándar (mancuernas, barras, máquinas, poleas).',
                                  style: context.bodyLarge.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Paso 4: Disponibilidad
                  _stepPage(
                    context,
                    title: '¿Cuánto tiempo tienes?',
                    subtitle: 'Ajustamos el plan a tu agenda real.',
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Días por semana',
                            style: context.titleMedium.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: VyroDesign.spaceM),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: colors.primary,
                              inactiveTrackColor: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                              thumbColor: colors.primary,
                              overlayColor: colors.primary.withValues(
                                alpha: 0.2,
                              ),
                              trackHeight: 6,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                            ),
                            child: Slider(
                              value: _days.toDouble(),
                              min: 2,
                              max: 6,
                              divisions: 4,
                              label: '$_days',
                              onChanged: (v) =>
                                  setState(() => _days = v.round()),
                            ),
                          ),
                          const SizedBox(height: VyroDesign.spaceXl),
                          Text(
                            'Minutos por sesión',
                            style: context.titleMedium.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: VyroDesign.spaceM),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: colors.primary,
                              inactiveTrackColor: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                              thumbColor: colors.primary,
                              overlayColor: colors.primary.withValues(
                                alpha: 0.2,
                              ),
                              trackHeight: 6,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 10,
                              ),
                            ),
                            child: Slider(
                              value: _minutes.toDouble(),
                              min: 15,
                              max: 90,
                              divisions: 5,
                              label: '$_minutes',
                              onChanged: (v) =>
                                  setState(() => _minutes = v.round()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Paso 5: Resumen
                  _stepPage(
                    context,
                    title: '¡Tu plan VYRO está listo!',
                    subtitle:
                        'Podrás cambiarlo cuando quieras desde tu perfil.',
                    children: [
                      _summaryCard('Objetivo', _goal, Icons.flag_rounded),
                      _summaryCard('Nivel', _level, Icons.trending_up_rounded),
                      _summaryCard(
                        'Lugar',
                        _location,
                        Icons.location_on_rounded,
                      ),
                      _summaryCard(
                        'Días / semana',
                        '$_days',
                        Icons.calendar_today_rounded,
                      ),
                      _summaryCard(
                        'Minutos / sesión',
                        '$_minutes',
                        Icons.access_time_rounded,
                      ),
                      _summaryCard(
                        'Equipamiento',
                        _equipment.join(', '),
                        Icons.fitness_center_rounded,
                      ),
                      const SizedBox(height: VyroDesign.spaceXxl),
                      VyroButton(
                        onPressed: _finish,
                        child: const Text('Comenzar mi entrenamiento'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Navegación inferior del onboarding
            Padding(
              padding: const EdgeInsets.all(VyroDesign.spaceL),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: VyroButton(
                        style: VyroButtonStyle.outline,
                        onPressed: _back,
                        child: const Text('Atrás'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: VyroDesign.spaceM),
                  Expanded(
                    child: VyroButton(
                      onPressed: _next,
                      child: Text(_step == 4 ? 'Finalizar' : 'Siguiente'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepPage(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.all(VyroDesign.spaceL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: VyroDesign.spaceM),
              Text(
                title,
                style: context.hero.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: VyroDesign.spaceM),
              Text(
                subtitle,
                style: context.bodyLarge.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: VyroDesign.spaceXxl),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(
        fontSize: VyroDesign.textBody,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon) {
    return VyroCard(
      padding: const EdgeInsets.all(VyroDesign.spaceM),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: VyroDesign.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: VyroDesign.textCaption,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceXs),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: VyroDesign.textTitle,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _locationIcon(String l) {
    return switch (l) {
      'Casa' => Icons.home_rounded,
      'Gimnasio' => Icons.fitness_center_rounded,
      'Ambos' => Icons.location_city_rounded,
      'Aire libre' => Icons.air_rounded,
      _ => Icons.location_on_rounded,
    };
  }
}
