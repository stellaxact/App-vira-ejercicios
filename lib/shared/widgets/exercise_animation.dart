import 'dart:async';

import 'package:flutter/material.dart';
import 'exercise_media.dart';
import 'movement_demo.dart';

/// Animación corta de un ejercicio: alterna la posición inicial y la final.
/// Imágenes de free-exercise-db (dominio público, Unlicense).
class ExerciseAnimation extends StatefulWidget {
  const ExerciseAnimation({
    super.key,
    required this.exerciseId,
    this.imageUrl,
  });

  final String exerciseId;

  /// Foto real del ejercicio. Se usa antes que la demostración esquemática.
  final String? imageUrl;

  @override
  State<ExerciseAnimation> createState() => _ExerciseAnimationState();
}

class _ExerciseAnimationState extends State<ExerciseAnimation> {
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    if ((widget.imageUrl == null || widget.imageUrl!.isEmpty) &&
        !kExerciseSlugs.containsKey(widget.exerciseId) &&
        _names.containsKey(widget.exerciseId)) {
      _timer = Timer.periodic(const Duration(milliseconds: 800), (_) {
        if (mounted) setState(() => _frame = 1 - _frame);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _photo(String url, Object key) => Image.network(
    url,
    key: ValueKey(key),
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => _localDemo(),
  );

  Widget _localDemo() => MovementDemo.supports(widget.exerciseId)
      ? MovementDemo(exerciseId: widget.exerciseId)
      : const Center(
          child: Icon(
            Icons.fitness_center,
            size: 56,
            color: Colors.black26,
          ),
        );

  @override
  Widget build(BuildContext context) {
    final slug = kExerciseSlugs[widget.exerciseId];
    if (slug != null) {
      return ExerciseVideo(slug: slug, posterUrl: widget.imageUrl);
    }
    final name = _names[widget.exerciseId];
    if (name != null) return _photos(name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _localDemo(),
    );
  }

  Widget _photos(String name) {
    const base =
        'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises';
    final url = widget.imageUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 220,
          width: double.infinity,
          color: Colors.white,
          child: url != null && url.isNotEmpty
              ? _photo(url, 'seed')
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _photo(
                    '$base/$name/$_frame.jpg',
                    '$name$_frame',
                  ),
                ),
        ),
      ),
    );
  }
}

const _names = {
  'pushup': 'Pushups',
  'bench_press': 'Barbell_Bench_Press_-_Medium_Grip',
  'dumbbell_press': 'Dumbbell_Bench_Press',
  'incline_pushup': 'Incline_Push-Up',
  'pullup': 'Pullups',
  'dumbbell_row': 'One-Arm_Dumbbell_Row',
  'lat_pulldown': 'Wide-Grip_Lat_Pulldown',
  'superman': 'Superman',
  'shoulder_press': 'Dumbbell_Shoulder_Press',
  'lateral_raise': 'Side_Lateral_Raise',
  'bicep_curl': 'Dumbbell_Bicep_Curl',
  'hammer_curl': 'Hammer_Curls',
  'tricep_dip': 'Bench_Dips',
  'tricep_pushdown': 'Triceps_Pushdown',
  'squat': 'Bodyweight_Squat',
  'goblet_squat': 'Goblet_Squat',
  'lunges': 'Bodyweight_Walking_Lunge',
  'romanian_deadlift': 'Romanian_Deadlift',
  'glute_bridge': 'Butt_Lift_Bridge',
  'hip_thrust': 'Barbell_Hip_Thrust',
  'calf_raise': 'Standing_Calf_Raises',
  'crunch': 'Crunches',
  'plank': 'Plank',
  'russian_twist': 'Russian_Twist',
  'mountain_climbers': 'Mountain_Climbers',
  'mountain_climber': 'Mountain_Climbers',
  'deadlift_barbell': 'Barbell_Deadlift',
  'barbell_row': 'Bent_Over_Barbell_Row',
  'barbell_row_variation': 'Bent_Over_Barbell_Row',
  'leg_press': 'Leg_Press',
  'band_pull_apart': 'Band_Pull_Apart',
  'band_squat': 'Squats_-_With_Bands',
  'stretch_hamstring': 'Hamstring_Stretch',
  'cat_cow': 'Cat_Stretch',
  'dead_bug': 'Dead_Bug',
  'single_leg_glute_bridge': 'Single_Leg_Glute_Bridge',
  'step_up': 'Dumbbell_Step_Ups',
  'romanian_deadlift_dumbbell': 'Stiff-Legged_Dumbbell_Deadlift',
  'face_pull': 'Face_Pull',
  'rear_delt_fly': 'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench',
  'chest_supported_row': 'Dumbbell_Incline_Row',
  'incline_dumbbell_press': 'Incline_Dumbbell_Press',
  'cable_chest_fly': 'Cable_Crossover',
  'machine_chest_press': 'Leverage_Chest_Press',
  'seated_cable_row': 'Seated_Cable_Rows',
  'reverse_lunge': 'Dumbbell_Rear_Lunge',
  'lying_leg_curl': 'Lying_Leg_Curls',
  'front_raise': 'Front_Dumbbell_Raise',
  'arnold_press': 'Arnold_Dumbbell_Press',
  'overhead_triceps_extension': 'Standing_Dumbbell_Triceps_Extension',
  'concentration_curl': 'Concentration_Curls',
  'bicycle_crunch': 'Air_Bike',
  'seated_calf_raise': 'Seated_Calf_Raise',
  'hip_flexor_stretch': 'Kneeling_Hip_Flexor',
  'child_pose': 'Childs_Pose',
};
