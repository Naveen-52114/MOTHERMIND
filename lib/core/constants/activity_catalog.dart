import '../../models/wellness_activity.dart';

class ActivityCatalog {
  ActivityCatalog._();

  static const List<WellnessActivity> all = [
    WellnessActivity(
      id: 'act_breathing_478',
      category: ActivityCategory.breathing,
      title: 'Calm 4-4-6 Postpartum Breathing',
      description:
          'Gentle paced inhale and slow exhale to quiet your nervous system in 3 minutes.',
      durationMinutes: 3,
      requiresMedicalClearance: false,
      instructions: [
        'Sit comfortably with your shoulders supported by a pillow.',
        'Breathe in softly through your nose for 4 seconds.',
        'Hold gently without tension for 4 seconds.',
        'Exhale slowly through pursed lips for 6 seconds.',
      ],
    ),
    WellnessActivity(
      id: 'act_breathing_box',
      category: ActivityCategory.breathing,
      title: 'Breathe-In & Breathe-Out Grounding',
      description:
          'Simple rhythmic inhale-exhale anchor you can do while resting or feeding.',
      durationMinutes: 4,
      requiresMedicalClearance: false,
      instructions: [
        'Rest one hand lightly over your heart and one on your belly.',
        'Inhale calmly as the circle expands.',
        'Exhale longer than you inhaled as the circle softens.',
      ],
    ),
    WellnessActivity(
      id: 'act_meditation_compassion',
      category: ActivityCategory.meditation,
      title: 'Guided Self-Compassion Meditation',
      description:
          'A quiet 5-minute mental pause to release guilt and soften self-criticism.',
      durationMinutes: 5,
      requiresMedicalClearance: false,
      instructions: [
        'Close or soften your eyes and notice any points of body tension.',
        'Acknowledge: "Learning to care for a baby and myself takes time."',
        'Let each exhale carry away one expectation you do not need today.',
      ],
    ),
    WellnessActivity(
      id: 'act_grounding_5senses',
      category: ActivityCategory.relaxation,
      title: '5-4-3-2-1 Sensory Grounding',
      description:
          'Quick calming anchor to step out of racing thoughts using your senses.',
      durationMinutes: 4,
      requiresMedicalClearance: false,
      instructions: [
        'Notice 5 calm things in the room around you.',
        'Feel 4 textures (your blanket, chair, baby\'s sleeve, your hands).',
        'Listen for 3 gentle sounds, 2 soft scents, and take 1 slow breath.',
      ],
    ),
    WellnessActivity(
      id: 'act_warm_compress',
      category: ActivityCategory.relaxation,
      title: 'Warm Shoulder & Neck Comfort Pause',
      description:
          'Soothing upper-body release for feeding and cradling tension.',
      durationMinutes: 5,
      requiresMedicalClearance: false,
      instructions: [
        'Place a warm cloth or wrap gently across your shoulders if available.',
        'Drop your shoulders away from your ears and unclench your jaw.',
        'Breathe softly for 6 slow cycles.',
      ],
    ),
    WellnessActivity(
      id: 'act_yoga_gentle',
      category: ActivityCategory.yoga,
      title: 'Gentle Postpartum Neck & Shoulder Yoga',
      description:
          'Slow seated stretches for feeding tension (requires clinician clearance).',
      durationMinutes: 8,
      requiresMedicalClearance: true,
      instructions: [
        'Confirm you have medical clearance for gentle postpartum movement.',
        'Sit upright and roll your shoulders slowly backward 5 times.',
        'Tilt your ear gently toward each shoulder without forcing.',
        'Stop immediately if you feel pain, dizziness, or pelvic pressure.',
      ],
    ),
    WellnessActivity(
      id: 'act_posture_stretch',
      category: ActivityCategory.yoga,
      title: 'Cleared Postpartum Gentle Mobility',
      description:
          'Light seated chest-opener and ankle circles (requires clinician clearance).',
      durationMinutes: 6,
      requiresMedicalClearance: true,
      instructions: [
        'Confirm clinician clearance before beginning gentle movement.',
        'Rotate both ankles slowly in circles 5 times each way.',
        'Open your palms gently outward on an inhale to ease upper-back stiffness.',
      ],
    ),
    WellnessActivity(
      id: 'act_walking_sunlight',
      category: ActivityCategory.walking,
      title: 'Mindful Daylight Walk',
      description:
          'Unrushed 10-minute gentle walk for fresh air and mood lift (requires clinician clearance).',
      durationMinutes: 10,
      requiresMedicalClearance: true,
      instructions: [
        'Ensure your healthcare provider has cleared you for walking.',
        'Walk at a slow, comfortable pace on flat ground.',
        'Notice 3 calm things you see and 2 soothing sounds around you.',
      ],
    ),
    WellnessActivity(
      id: 'act_relaxation_pmr',
      category: ActivityCategory.relaxation,
      title: 'Progressive Muscle Release',
      description:
          'Release jaw, shoulder, and hand tension in 6 quiet, guided minutes.',
      durationMinutes: 6,
      requiresMedicalClearance: false,
      instructions: [
        'Sit or lie back comfortably with your shoulders supported.',
        'Gently curl your toes for 3 seconds, then let them go completely heavy.',
        'Relax your jaw, drop your shoulders, and unclench your hands.',
      ],
    ),
    WellnessActivity(
      id: 'act_music_lull',
      category: ActivityCategory.music,
      title: 'Calming Music & Quiet Pause',
      description:
          'Five minutes of slow breathing paired with soft background music or quiet stillness.',
      durationMinutes: 5,
      requiresMedicalClearance: false,
      instructions: [
        'Dim bright lights or settle into a quiet corner if possible.',
        'Optional: play your favorite slow instrumental or nature track softly nearby.',
        'Follow the gentle timer and allow your eyes to rest without checking messages.',
      ],
    ),
    WellnessActivity(
      id: 'act_evening_lull',
      category: ActivityCategory.music,
      title: 'Evening Wind-Down Pause',
      description:
          'Gentle evening sensory break to help transition from baby care to rest.',
      durationMinutes: 8,
      requiresMedicalClearance: false,
      instructions: [
        'Lower screen brightness and rest your shoulders against a pillow.',
        'Optional: play gentle acoustic or rain audio softly in the background.',
        'Lengthen each exhale while tapping off each step as you unwind.',
      ],
    ),
    WellnessActivity(
      id: 'act_journaling_release',
      category: ActivityCategory.journaling,
      title: 'Three-Line Emotional Journaling',
      description:
          'Unload heavy thoughts onto paper or private notes without judgment.',
      durationMinutes: 5,
      requiresMedicalClearance: false,
      instructions: [
        'Write one sentence about what felt hardest today.',
        'Write one small thing your body or heart handled well today.',
        'Write one small ask you can make of someone you trust.',
      ],
    ),
    WellnessActivity(
      id: 'act_gratitude_note',
      category: ActivityCategory.journaling,
      title: 'One-Minute Self-Kindness Note',
      description:
          'Write one compassionate sentence to yourself as you would to a dear friend.',
      durationMinutes: 3,
      requiresMedicalClearance: false,
      instructions: [
        'Think of what you would gently tell another new mother today.',
        'Write that same encouraging sentence for yourself.',
      ],
    ),
    WellnessActivity(
      id: 'act_social_reachout',
      category: ActivityCategory.social,
      title: 'Reach Out to a Trusted Person',
      description:
          'Guided prompt to message or call a family member or trusted friend.',
      durationMinutes: 5,
      requiresMedicalClearance: false,
      instructions: [
        'Choose one trusted family member or friend.',
        'Use a simple script: "Today feels a bit heavy—could you sit with me or help with one small task?"',
        'Accept help without apologizing.',
      ],
    ),
    WellnessActivity(
      id: 'act_rest_reset',
      category: ActivityCategory.rest,
      title: 'Rest & Sleep Support Reset',
      description:
          'Practical wind-down routine to help your mind settle when baby sleeps.',
      durationMinutes: 7,
      requiresMedicalClearance: false,
      instructions: [
        'Silence non-urgent notifications for the next hour.',
        'Do 6 slow exhale breaths to lower racing thoughts.',
        'If sleep does not come, allow horizontal quiet rest with closed eyes.',
      ],
    ),
    WellnessActivity(
      id: 'act_hydration_rest',
      category: ActivityCategory.rest,
      title: 'Nourish, Hydrate & Pause Check',
      description:
          'Quick gentle check for water, a warm snack, and 3 minutes off your feet.',
      durationMinutes: 4,
      requiresMedicalClearance: false,
      instructions: [
        'Drink a glass of water or warm herbal tea slowly.',
        'Have a simple, nourishing bite if you skipped eating earlier.',
        'Sit or lie back comfortably for 3 quiet minutes.',
      ],
    ),
  ];

  static WellnessActivity byId(String id) {
    return all.firstWhere(
      (a) => a.id == id,
      orElse: () => all.first,
    );
  }
}
