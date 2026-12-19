import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// Videos de github.com/aurense/exercise-db-with-videos (MIT el c\u00f3digo; el autor
// avisa que el origen de los videos es incierto: probar, no publicar en tiendas).
const _base = 'https://pub-585d42eb1aa64a67aedf483ec328d3fe.r2.dev';

const kExerciseSlugs = {
  'pushup': 'push-ups',
  'bench_press': 'barbell-bench-press',
  'incline_pushup': 'incline-push-ups',
  'pullup': 'pull-up-wide-front-grip',
  'dumbbell_row': 'dumbbell-bent-over-row',
  'lat_pulldown': 'cable-pulldown',
  'shoulder_press': 'dumbbell-alternate-shoulder-press',
  'lateral_raise': 'dumbbell-lateral-raise',
  'bicep_curl': 'dumbbell-biceps-curl',
  'hammer_curl': 'dumbbell-cross-body-hammer-curl',
  'tricep_dip': 'bench-dips',
  'tricep_pushdown': 'cable-triceps-pushdown',
  'squat': 'squat',
  'goblet_squat': 'dumbbell-goblet-squat',
  'lunges': 'dumbbell-lunge',
  'romanian_deadlift': 'barbell-straight-leg-deadlift',
  'calf_raise': 'dumbbell-standing-calf-raise',
  'crunch': 'crunch-on-bench',
  'jumping_jacks': 'jumping-jack',
  'burpees': 'burpee',
  'barbell_row': 'barbell-underhand-bent-over-row',
  'barbell_row_variation': 'barbell-underhand-bent-over-row',
  'leg_press': 'lever-horizontal-leg-press',
  'stretch_hamstring': 'stretching-hamstring-stretch',
  'romanian_deadlift_dumbbell': 'dumbbell-stiff-leg-deadlift',
  'rear_delt_fly': 'dumbbell-incline-rear-lateral-raise',
  'chest_supported_row': 'dumbbell-incline-row',
  'side_plank': 'side-bridge-side-plank',
  'incline_dumbbell_press': 'dumbbell-incline-bench-press',
  'cable_chest_fly': 'cable-standing-fly-crossover-fly',
  'machine_chest_press': 'lever-lying-chest-press',
  'seated_cable_row': 'cable-seated-row-wide-grip',
  'lying_leg_curl': 'lever-lying-leg-curl',
  'front_raise': 'dumbbell-front-raise',
  'arnold_press': 'dumbbell-arnold-press',
  'overhead_triceps_extension': 'dumbbell-seated-triceps-extension',
  'concentration_curl': 'dumbbell-concentration-curl',
  'bicycle_crunch': '45-degree-bycicle-twisting-crunch',
  'seated_calf_raise': 'dumbbell-seated-calf-raise',
  'hip_flexor_stretch': 'stretching-crossover-kneeling-hip-flexor-stretch',
  'thoracic_rotation': 'stretching-kneeling-back-rotation-stretch',
};

const kExercisePhotoFolders = {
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
  'bicep_curl': 'Dumbbell_Biceps_Curl',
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
  'romanian_deadlift_dumbbell': 'Stiff-Legged_Dumbbell_Raise',
  'face_pull': 'Face_Pull',
  'rear_delt_fly': 'Bent_Over_Barbell_Rear_Lateral_Raise_With_Head_On_Bench',
  'chest_supported_row': 'Dumbbell_Incline_Row',
  'incline_dumbbell_press': 'Dumbbell_Incline_Bench_Press',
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
  'seated_calf_raise': 'Standing_Calf_Raise',
  'hip_flexor_stretch': 'Kneeling_Hip_Flexor',
  'child_pose': 'Childs_Pose',
};

/// Foto de free-exercise-db (dominio público) para el ejercicio.
String exercisePhotoUrl(String id) {
  final folder = kExercisePhotoFolders[id];
  return folder == null
      ? ''
      : 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/$folder/0.jpg';
}

String _poster(String slug) => '$_base/exercise-posters/male/$slug.jpg';

/// Miniatura del video si existe; si no, la imagen que ya ten\u00eda el ejercicio.
String exerciseImageUrl(String id, String fallback) {
  final photo = exercisePhotoUrl(id);
  if (photo.isNotEmpty) return photo;
  final slug = kExerciseSlugs[id];
  if (slug != null) return _poster(slug);
  return fallback;
}

/// Video corto en bucle y sin sonido. Muestra la miniatura mientras carga.
class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({super.key, required this.slug, this.posterUrl});

  final String slug;

  /// Imagen del catálogo si el poster remoto no está disponible.
  final String? posterUrl;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  VideoPlayerController? _c;

  @override
  void initState() {
    super.initState();
    final c = VideoPlayerController.networkUrl(
      Uri.parse('$_base/exercise-videos/male/${widget.slug}.mp4'),
    );
    _c = c;
    c
        .initialize()
        .then((_) {
          if (!mounted) return;
          c
            ..setLooping(true)
            ..setVolume(0)
            ..play();
          setState(() {});
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final ready = c != null && c.value.isInitialized;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ColoredBox(
            color: Colors.white,
            child: ready
                ? FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: c.value.size.width,
                      height: c.value.size.height,
                      child: VideoPlayer(c),
                    ),
                  )
                : Image.network(
                    _poster(widget.slug),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        widget.posterUrl == null || widget.posterUrl!.isEmpty
                        ? const Icon(
                            Icons.fitness_center,
                            size: 56,
                            color: Colors.black26,
                          )
                        : Image.network(
                            widget.posterUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.fitness_center,
                              size: 56,
                              color: Colors.black26,
                            ),
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}
