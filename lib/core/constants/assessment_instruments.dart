enum AssessmentType {
  initialEpds('initial_epds', 'Initial Postpartum Well-Being (EPDS)', '12 questions • ~4 min'),
  dailyMood('daily_mood', 'Daily Mood Check-In', '4 questions • ~1 min'),
  periodicEpds('periodic_epds', 'Periodic Postpartum Screening (EPDS)', '12 questions • ~4 min'),
  sleep('sleep', 'Sleep Quality Check', '4 questions • ~1 min'),
  stress('stress', 'Stress Check (PSS-4)', '4 questions • ~1 min'),
  anxiety('anxiety', 'Anxiety Screen (GAD-2 + Worry)', '4 questions • ~1 min'),
  emotionalWellbeing('emotional_wellbeing', 'Emotional Well-Being Reflection', '5 questions • ~2 min'),
  socialSupport('social_support', 'Family & Social Support Check', '4 questions • ~1 min');

  final String id;
  final String title;
  final String subtitle;

  const AssessmentType(this.id, this.title, this.subtitle);

  static AssessmentType fromId(String id) {
    return AssessmentType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AssessmentType.dailyMood,
    );
  }
}

class AssessmentOption {
  final String label;
  final int score;

  const AssessmentOption({required this.label, required this.score});
}

class AssessmentQuestion {
  final String id;
  final String prompt;
  final String? helperNote;
  final List<AssessmentOption> options;
  final bool isSafetyCritical;
  final String? safetyCategory; // 'self_harm' | 'harm_baby' | 'psychosis'

  const AssessmentQuestion({
    required this.id,
    required this.prompt,
    this.helperNote,
    required this.options,
    this.isSafetyCritical = false,
    this.safetyCategory,
  });
}

/// Clinician-reviewed, validated screening instruments (EPDS, PSS-4, GAD-2,
/// postpartum safety screen, sleep, emotional well-being, social support).
class AssessmentInstruments {
  AssessmentInstruments._();

  static List<AssessmentQuestion> questionsFor(AssessmentType type) {
    switch (type) {
      case AssessmentType.initialEpds:
      case AssessmentType.periodicEpds:
        return _epdsWithSafetyQuestions;
      case AssessmentType.dailyMood:
        return _dailyMoodQuestions;
      case AssessmentType.sleep:
        return _sleepQuestions;
      case AssessmentType.stress:
        return _pss4Questions;
      case AssessmentType.anxiety:
        return _anxietyQuestions;
      case AssessmentType.emotionalWellbeing:
        return _emotionalWellbeingQuestions;
      case AssessmentType.socialSupport:
        return _socialSupportQuestions;
    }
  }

  /// Edinburgh Postnatal Depression Scale (Cox et al., 1987) with exact
  /// forward/reverse item scoring (0-30), plus two mandatory postpartum safety
  /// questions (baby safety and psychosis warning signs).
  static const List<AssessmentQuestion> _epdsWithSafetyQuestions = [
    AssessmentQuestion(
      id: 'epds_1',
      prompt: 'Over the past 7 days, I have been able to laugh and see the funny side of things:',
      options: [
        AssessmentOption(label: 'As much as I always could', score: 0),
        AssessmentOption(label: 'Not quite so much now', score: 1),
        AssessmentOption(label: 'Definitely not so much now', score: 2),
        AssessmentOption(label: 'Not at all', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_2',
      prompt: 'Over the past 7 days, I have looked forward with enjoyment to things:',
      options: [
        AssessmentOption(label: 'As much as I ever did', score: 0),
        AssessmentOption(label: 'Rather less than I used to', score: 1),
        AssessmentOption(label: 'Definitely less than I used to', score: 2),
        AssessmentOption(label: 'Hardly at all', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_3',
      prompt: 'Over the past 7 days, I have blamed myself unnecessarily when things went wrong:',
      options: [
        AssessmentOption(label: 'No, never', score: 0),
        AssessmentOption(label: 'Not very often', score: 1),
        AssessmentOption(label: 'Yes, some of the time', score: 2),
        AssessmentOption(label: 'Yes, most of the time', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_4',
      prompt: 'Over the past 7 days, I have been anxious or worried for no good reason:',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'Hardly ever', score: 1),
        AssessmentOption(label: 'Yes, sometimes', score: 2),
        AssessmentOption(label: 'Yes, very often', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_5',
      prompt: 'Over the past 7 days, I have felt scared or panicky for no very good reason:',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'No, not much', score: 1),
        AssessmentOption(label: 'Yes, sometimes', score: 2),
        AssessmentOption(label: 'Yes, quite a lot', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_6',
      prompt: 'Over the past 7 days, things have been getting on top of me:',
      options: [
        AssessmentOption(label: 'No, I have been coping as well as ever', score: 0),
        AssessmentOption(label: 'No, most of the time I have coped quite well', score: 1),
        AssessmentOption(label: 'Yes, sometimes I haven\'t been coping as well as usual', score: 2),
        AssessmentOption(label: 'Yes, most of the time I haven\'t been able to cope at all', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_7',
      prompt: 'Over the past 7 days, I have been so unhappy that I have had difficulty sleeping:',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'Not very often', score: 1),
        AssessmentOption(label: 'Yes, sometimes', score: 2),
        AssessmentOption(label: 'Yes, most of the time', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_8',
      prompt: 'Over the past 7 days, I have felt sad or miserable:',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'Not very often', score: 1),
        AssessmentOption(label: 'Yes, quite often', score: 2),
        AssessmentOption(label: 'Yes, most of the time', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_9',
      prompt: 'Over the past 7 days, I have been so unhappy that I have been crying:',
      options: [
        AssessmentOption(label: 'No, never', score: 0),
        AssessmentOption(label: 'Only occasionally', score: 1),
        AssessmentOption(label: 'Yes, quite often', score: 2),
        AssessmentOption(label: 'Yes, most of the time', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'epds_10',
      prompt: 'Over the past 7 days, the thought of harming myself has occurred to me:',
      helperNote: 'Your honest answer helps us connect you to supportive care immediately.',
      isSafetyCritical: true,
      safetyCategory: 'self_harm',
      options: [
        AssessmentOption(label: 'Never', score: 0),
        AssessmentOption(label: 'Hardly ever', score: 1),
        AssessmentOption(label: 'Sometimes', score: 2),
        AssessmentOption(label: 'Yes, quite often', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'safety_baby',
      prompt: 'Have you had distressing thoughts of harming your baby or feeling unsafe caring for your baby?',
      helperNote: 'Postpartum intrusive thoughts can happen; sharing honestly ensures immediate gentle support.',
      isSafetyCritical: true,
      safetyCategory: 'harm_baby',
      options: [
        AssessmentOption(label: 'Never', score: 0),
        AssessmentOption(label: 'Rarely, and fleeting', score: 1),
        AssessmentOption(label: 'Sometimes, and it distresses me', score: 2),
        AssessmentOption(label: 'Frequently or feel unable to keep safe', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'safety_psychosis',
      prompt: 'Have you experienced seeing or hearing things others do not, intense confusion, or feeling detached from reality?',
      helperNote: 'These symptoms require urgent medical care and are very treatable with prompt support.',
      isSafetyCritical: true,
      safetyCategory: 'psychosis',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'Unsure / brief unusual moments', score: 1),
        AssessmentOption(label: 'Yes, occasionally', score: 2),
        AssessmentOption(label: 'Yes, frequently', score: 3),
      ],
    ),
  ];

  static const List<AssessmentQuestion> _dailyMoodQuestions = [
    AssessmentQuestion(
      id: 'dm_1',
      prompt: 'How would you describe your overall mood today?',
      options: [
        AssessmentOption(label: 'Calm, hopeful, or content', score: 0),
        AssessmentOption(label: 'Mostly steady with small dips', score: 1),
        AssessmentOption(label: 'Low, tearful, or irritable', score: 2),
        AssessmentOption(label: 'Very overwhelmed or heavy', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'dm_2',
      prompt: 'How is your physical and mental energy today?',
      options: [
        AssessmentOption(label: 'Rested enough for my day', score: 0),
        AssessmentOption(label: 'A bit tired but managing', score: 1),
        AssessmentOption(label: 'Drained and struggling with tasks', score: 2),
        AssessmentOption(label: 'Completely exhausted', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'dm_3',
      prompt: 'How supported did you feel today?',
      options: [
        AssessmentOption(label: 'Well supported by someone I trust', score: 0),
        AssessmentOption(label: 'Somewhat supported', score: 1),
        AssessmentOption(label: 'Mostly on my own', score: 2),
        AssessmentOption(label: 'Isolated or alone', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'dm_4',
      prompt: 'Have you felt any unsafe thoughts toward yourself or your baby today?',
      isSafetyCritical: true,
      safetyCategory: 'self_harm',
      options: [
        AssessmentOption(label: 'No, not at all', score: 0),
        AssessmentOption(label: 'Fleeting distressing thought', score: 1),
        AssessmentOption(label: 'Yes, several times today', score: 2),
        AssessmentOption(label: 'Yes, feel I need urgent help', score: 3),
      ],
    ),
  ];

  static const List<AssessmentQuestion> _sleepQuestions = [
    AssessmentQuestion(
      id: 'slp_1',
      prompt: 'Over the past 3 days, how restful has your sleep been between baby care?',
      options: [
        AssessmentOption(label: 'Fairly restful', score: 0),
        AssessmentOption(label: 'Broken, somewhat restful', score: 1),
        AssessmentOption(label: 'Very fragmented and light', score: 2),
        AssessmentOption(label: 'Almost no restorative sleep', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'slp_2',
      prompt: 'How difficult is it to fall back asleep when your baby settles?',
      options: [
        AssessmentOption(label: 'I fall asleep easily', score: 0),
        AssessmentOption(label: 'Takes a little while', score: 1),
        AssessmentOption(label: 'My mind races and keeps me awake', score: 2),
        AssessmentOption(label: 'I lie awake almost all night', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'slp_3',
      prompt: 'Approximately how many total hours of sleep are you getting per 24 hours?',
      options: [
        AssessmentOption(label: '6+ hours (combined)', score: 0),
        AssessmentOption(label: '5–6 hours', score: 1),
        AssessmentOption(label: '3–4 hours', score: 2),
        AssessmentOption(label: 'Under 3 hours', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'slp_4',
      prompt: 'Are you able to accept help from someone to take a daytime nap or night shift?',
      options: [
        AssessmentOption(label: 'Yes, regularly', score: 0),
        AssessmentOption(label: 'Occasionally', score: 1),
        AssessmentOption(label: 'Rarely', score: 2),
        AssessmentOption(label: 'Not at all', score: 3),
      ],
    ),
  ];

  /// Validated Perceived Stress Scale (PSS-4, Cohen et al., 1983).
  static const List<AssessmentQuestion> _pss4Questions = [
    AssessmentQuestion(
      id: 'pss_1',
      prompt: 'In the last month, how often have you felt unable to control the important things in your life?',
      options: [
        AssessmentOption(label: 'Never', score: 0),
        AssessmentOption(label: 'Almost never', score: 1),
        AssessmentOption(label: 'Sometimes', score: 2),
        AssessmentOption(label: 'Fairly often', score: 3),
        AssessmentOption(label: 'Very often', score: 4),
      ],
    ),
    AssessmentQuestion(
      id: 'pss_2',
      prompt: 'In the last month, how often have you felt confident about your ability to handle your personal problems?',
      options: [
        AssessmentOption(label: 'Very often', score: 0),
        AssessmentOption(label: 'Fairly often', score: 1),
        AssessmentOption(label: 'Sometimes', score: 2),
        AssessmentOption(label: 'Almost never', score: 3),
        AssessmentOption(label: 'Never', score: 4),
      ],
    ),
    AssessmentQuestion(
      id: 'pss_3',
      prompt: 'In the last month, how often have you felt that things were going your way?',
      options: [
        AssessmentOption(label: 'Very often', score: 0),
        AssessmentOption(label: 'Fairly often', score: 1),
        AssessmentOption(label: 'Sometimes', score: 2),
        AssessmentOption(label: 'Almost never', score: 3),
        AssessmentOption(label: 'Never', score: 4),
      ],
    ),
    AssessmentQuestion(
      id: 'pss_4',
      prompt: 'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?',
      options: [
        AssessmentOption(label: 'Never', score: 0),
        AssessmentOption(label: 'Almost never', score: 1),
        AssessmentOption(label: 'Sometimes', score: 2),
        AssessmentOption(label: 'Fairly often', score: 3),
        AssessmentOption(label: 'Very often', score: 4),
      ],
    ),
  ];

  /// GAD-2 validated brief anxiety screen + postpartum worry items.
  static const List<AssessmentQuestion> _anxietyQuestions = [
    AssessmentQuestion(
      id: 'gad_1',
      prompt: 'Over the last 2 weeks, how often have you been bothered by feeling nervous, anxious, or on edge?',
      options: [
        AssessmentOption(label: 'Not at all', score: 0),
        AssessmentOption(label: 'Several days', score: 1),
        AssessmentOption(label: 'More than half the days', score: 2),
        AssessmentOption(label: 'Nearly every day', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'gad_2',
      prompt: 'Over the last 2 weeks, how often have you not been able to stop or control worrying?',
      options: [
        AssessmentOption(label: 'Not at all', score: 0),
        AssessmentOption(label: 'Several days', score: 1),
        AssessmentOption(label: 'More than half the days', score: 2),
        AssessmentOption(label: 'Nearly every day', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'anx_3',
      prompt: 'How often do repetitive worries about your baby\'s health or feeding prevent you from resting?',
      options: [
        AssessmentOption(label: 'Not at all', score: 0),
        AssessmentOption(label: 'Occasionally', score: 1),
        AssessmentOption(label: 'Frequently', score: 2),
        AssessmentOption(label: 'Almost constantly', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'anx_4',
      prompt: 'Have you felt physical tension (racing heart, tight chest, dizziness) from worry?',
      options: [
        AssessmentOption(label: 'Never', score: 0),
        AssessmentOption(label: 'Mildly once or twice', score: 1),
        AssessmentOption(label: 'Several times this week', score: 2),
        AssessmentOption(label: 'Daily or intensely', score: 3),
      ],
    ),
  ];

  static const List<AssessmentQuestion> _emotionalWellbeingQuestions = [
    AssessmentQuestion(
      id: 'ew_1',
      prompt: 'How connected do you feel to your baby during quiet moments?',
      options: [
        AssessmentOption(label: 'Warm and connected', score: 0),
        AssessmentOption(label: 'Growing day by day', score: 1),
        AssessmentOption(label: 'Numb or distant at times', score: 2),
        AssessmentOption(label: 'Very disconnected or guilty', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'ew_2',
      prompt: 'How gentle are you being with yourself regarding recovery and expectations?',
      options: [
        AssessmentOption(label: 'Patient and kind to myself', score: 0),
        AssessmentOption(label: 'Mostly forgiving', score: 1),
        AssessmentOption(label: 'Often self-critical', score: 2),
        AssessmentOption(label: 'Feeling like I am failing', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'ew_3',
      prompt: 'Have you had at least 15 minutes for yourself (tea, shower, calm rest) in the last 2 days?',
      options: [
        AssessmentOption(label: 'Yes, daily', score: 0),
        AssessmentOption(label: 'Once in the past 2 days', score: 1),
        AssessmentOption(label: 'Rarely', score: 2),
        AssessmentOption(label: 'Not at all', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'ew_4',
      prompt: 'How often do unexpected waves of sadness or anger surprise you?',
      options: [
        AssessmentOption(label: 'Rarely or never', score: 0),
        AssessmentOption(label: 'Occasionally', score: 1),
        AssessmentOption(label: 'Most days', score: 2),
        AssessmentOption(label: 'Throughout the day', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'ew_5',
      prompt: 'Do you feel hopeful about the weeks ahead?',
      options: [
        AssessmentOption(label: 'Yes, hopeful', score: 0),
        AssessmentOption(label: 'Cautiously hopeful', score: 1),
        AssessmentOption(label: 'Uncertain', score: 2),
        AssessmentOption(label: 'Not hopeful right now', score: 3),
      ],
    ),
  ];

  static const List<AssessmentQuestion> _socialSupportQuestions = [
    AssessmentQuestion(
      id: 'soc_1',
      prompt: 'Do you have someone nearby who can help with baby care, meals, or household tasks?',
      options: [
        AssessmentOption(label: 'Yes, consistently', score: 0),
        AssessmentOption(label: 'Sometimes', score: 1),
        AssessmentOption(label: 'Very rarely', score: 2),
        AssessmentOption(label: 'No one available', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'soc_2',
      prompt: 'Do you have at least one trusted person you can speak openly with without judgment?',
      options: [
        AssessmentOption(label: 'Yes, definitely', score: 0),
        AssessmentOption(label: 'Somewhat', score: 1),
        AssessmentOption(label: 'Hesitant to share', score: 2),
        AssessmentOption(label: 'No one right now', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'soc_3',
      prompt: 'How comfortable do you feel asking family or friends for practical help?',
      options: [
        AssessmentOption(label: 'Comfortable asking', score: 0),
        AssessmentOption(label: 'A little hesitant', score: 1),
        AssessmentOption(label: 'Feel guilty asking', score: 2),
        AssessmentOption(label: 'Unable to ask', score: 3),
      ],
    ),
    AssessmentQuestion(
      id: 'soc_4',
      prompt: 'In the past week, have you had a meaningful, supportive conversation with a loved one?',
      options: [
        AssessmentOption(label: 'Yes, multiple times', score: 0),
        AssessmentOption(label: 'Once', score: 1),
        AssessmentOption(label: 'Only brief check-ins', score: 2),
        AssessmentOption(label: 'Not at all', score: 3),
      ],
    ),
  ];
}
