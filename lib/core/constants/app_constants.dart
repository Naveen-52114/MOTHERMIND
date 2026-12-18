class AppConstants {
  AppConstants._();

  static const String appName = 'MOTHERMIND';
  static const String tagline = 'Supporting Mothers. Strengthening Minds.';

  // Verified India Emergency & Mental Health Support Helplines
  static const String teleManasNumber = '14416';
  static const String teleManasAltNumber = '18008914416';
  static const String emergencyNumber = '112';

  static const String medicalDisclaimer =
      'MOTHERMIND is a postpartum emotional wellness support tool and is NOT a medical device or a replacement for professional medical diagnosis, monitoring, or treatment. Always consult your obstetrician, physician, or qualified mental health professional for medical concerns.';

  static const String monitoringDisclaimer =
      'Check-ins are voluntary self-reflections. No clinician is monitoring entries in real time. In urgent distress, please use Emergency Assistance immediately.';

  static const List<String> supportedLanguages = [
    'English',
    'Hindi',
    'Tamil',
    'Telugu',
    'Kannada',
    'Malayalam',
    'Bengali',
    'Marathi',
  ];

  static const String informedConsentSummary =
      'Before collecting your postpartum health and emotional well-being information, please review and consent:\n\n'
      '1. Purpose: MOTHERMIND helps you reflect on your mood, sleep, stress, anxiety, and recovery to offer tailored wellness activities and encourage timely professional care.\n'
      '2. Voluntary Use & Non-Diagnostic: Screening instruments (such as EPDS) provide educational well-being insights, not a clinical diagnosis.\n'
      '3. Data Privacy: Your records are stored under your unique Firebase account and protected by strict access rules. Sensitive health details are never shown on lock-screen notifications.\n'
      '4. Your Control: You may edit your profile or permanently delete your account and all health records at any time.';

  static const String privacyPolicyText =
      'MOTHERMIND Privacy Policy\n\n'
      '• Data Collected: Profile details (name, age, delivery date, recovery stage, language, support network), voluntary assessment scores, mood logs, activity completions, feedback, and notification preferences.\n'
      '• Isolation & Security: All records are tied strictly to your authenticated Firebase User ID. Only you can read or delete your records.\n'
      '• No Sale or Ad Sharing: Health data is never sold, shared with advertisers, or logged in application telemetry.\n'
      '• Offline Safety: Emergency helpline information (Tele-MANAS 14416, Emergency 112) works offline without storing personal identifiers.\n'
      '• Account & Data Deletion: You can permanently erase all Firestore records and your authentication account from Profile → Privacy & Account Controls.';

  static const String termsOfServiceText =
      'MOTHERMIND Terms of Service\n\n'
      '1. Wellness Support Only: MOTHERMIND does not replace obstetric, pediatric, psychiatric, or emergency medical care.\n'
      '2. Physical Activity Caution: Gentle postpartum movement and yoga suggestions must only be followed if cleared by your healthcare provider.\n'
      '3. Emergency Situations: If you experience thoughts of harming yourself, harming your baby, severe confusion, or hallucinations, contact Tele-MANAS (14416), Emergency (112), or your nearest hospital immediately.\n'
      '4. Accuracy: Please answer check-ins honestly to receive the most relevant supportive suggestions.';
}
