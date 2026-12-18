import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/assessment_instruments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/user_preferences.dart';
import '../../models/user_profile.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/primary_button.dart';
import '../assessment/assessment_runner_screen.dart';
import '../shell/main_shell_screen.dart';

class ConsentProfileScreen extends StatefulWidget {
  final bool isInitialSetup;

  const ConsentProfileScreen({super.key, this.isInitialSetup = false});

  @override
  State<ConsentProfileScreen> createState() => _ConsentProfileScreenState();
}

class _ConsentProfileScreenState extends State<ConsentProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _emotionalController;
  late final TextEditingController _trustedNameController;
  late final TextEditingController _trustedPhoneController;

  DateTime _deliveryDate = DateTime.now().subtract(const Duration(days: 21));
  String? _deliveryType;
  String _preferredLanguage = 'English';
  PhysicalRecoveryStatus _recoveryStatus = PhysicalRecoveryStatus.restingOnly;
  FamilySupportLevel _supportLevel = FamilySupportLevel.moderate;
  bool _consentAccepted = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    final existing = appState.profile;
    _nameController = TextEditingController(
      text: existing?.fullName ?? appState.currentDisplayName ?? '',
    );
    _ageController = TextEditingController(
      text: existing != null ? existing.age.toString() : '28',
    );
    _emotionalController = TextEditingController(
      text: existing?.emotionalBaseline ?? 'Adjusting to postpartum routine',
    );
    _trustedNameController =
        TextEditingController(text: existing?.trustedContactName ?? '');
    _trustedPhoneController =
        TextEditingController(text: existing?.trustedContactPhone ?? '');

    if (existing != null) {
      _deliveryDate = existing.deliveryDate;
      _deliveryType = existing.deliveryType;
      _preferredLanguage = existing.preferredLanguage;
      _recoveryStatus = existing.physicalRecoveryStatus;
      _supportLevel = existing.familySupportLevel;
      _consentAccepted = existing.consentAccepted;
    }
    _notificationsEnabled = appState.preferences?.notificationsEnabled ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emotionalController.dispose();
    _trustedNameController.dispose();
    _trustedPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime.now().subtract(const Duration(days: 730)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _deliveryDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_consentAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please review and accept informed consent before saving health information.',
          ),
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final appState = context.read<AppState>();
    final uid = appState.currentUid;
    if (uid == null) return;

    final now = DateTime.now();
    final existing = appState.profile;
    final profile = UserProfile(
      uid: uid,
      fullName: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      deliveryDate: _deliveryDate,
      deliveryType: _deliveryType,
      preferredLanguage: _preferredLanguage,
      physicalRecoveryStatus: _recoveryStatus,
      emotionalBaseline: _emotionalController.text.trim(),
      familySupportLevel: _supportLevel,
      trustedContactName: _trustedNameController.text.trim(),
      trustedContactPhone: _trustedPhoneController.text.trim(),
      consentAccepted: true,
      consentTimestamp: existing?.consentTimestamp ?? now,
      aiPersonalizationConsent: false,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final nextPrefs = (appState.preferences ??
            UserPreferences(userId: uid, updatedAt: now))
        .copyWith(
      notificationsEnabled: _notificationsEnabled,
      aiCompanionEnabled: false,
    );

    try {
      await appState.saveProfile(profile, updatedPreferences: nextPrefs);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save profile: $e')),
      );
      return;
    }

    if (!mounted) return;
    if (widget.isInitialSetup) {
      // Proceed to initial mental health assessment, then Home Shell
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const AssessmentRunnerScreen(
            type: AssessmentType.initialEpds,
            navigateToShellOnFinish: true,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated safely.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AppState>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isInitialSetup ? 'Consent & Mother Profile' : 'Edit Profile',
        ),
        actions: widget.isInitialSetup
            ? [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const MainShellScreen(),
                      ),
                    );
                  },
                  child: const SizedBox.shrink(),
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.primaryPurple,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Informed Consent',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppConstants.informedConsentSummary,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        CheckboxListTile(
                          value: _consentAccepted,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primaryPurple,
                          title: const Text(
                            'I understand and consent to MOTHERMIND storing my voluntary postpartum wellness reflections.',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          onChanged: (val) =>
                              setState(() => _consentAccepted = val ?? false),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Mother Details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Please enter your name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age *',
                            prefixIcon: Icon(Icons.cake_outlined),
                          ),
                          validator: (v) {
                            final age = int.tryParse(v ?? '');
                            if (age == null || age < 15 || age > 65) {
                              return 'Enter an age between 15 and 65';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppColors.borderSoft),
                          ),
                          tileColor: AppColors.surfaceWhite,
                          leading: const Icon(Icons.calendar_today_rounded),
                          title: const Text('Delivery Date'),
                          subtitle: Text(
                            DateFormat('dd MMM yyyy').format(_deliveryDate),
                          ),
                          trailing: const Text(
                            'Change',
                            style: TextStyle(
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: _pickDeliveryDate,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _deliveryType,
                          decoration: const InputDecoration(
                            labelText: 'Delivery Type (Optional)',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Vaginal Delivery',
                              child: Text('Vaginal Delivery'),
                            ),
                            DropdownMenuItem(
                              value: 'Cesarean (C-Section)',
                              child: Text('Cesarean (C-Section)'),
                            ),
                            DropdownMenuItem(
                              value: 'Assisted Delivery',
                              child: Text('Assisted Delivery'),
                            ),
                            DropdownMenuItem(
                              value: 'Prefer not to say',
                              child: Text('Prefer not to say'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _deliveryType = v),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _preferredLanguage,
                          decoration: const InputDecoration(
                            labelText: 'Preferred Language',
                          ),
                          items: AppConstants.supportedLanguages
                              .map(
                                (lang) => DropdownMenuItem(
                                  value: lang,
                                  child: Text(lang),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _preferredLanguage = v);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Recovery, Well-Being & Support',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<PhysicalRecoveryStatus>(
                          initialValue: _recoveryStatus,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Physical Recovery Status',
                          ),
                          items: PhysicalRecoveryStatus.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _recoveryStatus = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emotionalController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'How have you been feeling emotionally?',
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<FamilySupportLevel>(
                          initialValue: _supportLevel,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Available Family & Social Support',
                          ),
                          items: FamilySupportLevel.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _supportLevel = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _trustedNameController,
                          decoration: const InputDecoration(
                            labelText: 'Trusted Support Person Name (Optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _trustedPhoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Trusted Support Phone (Optional)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          value: _notificationsEnabled,
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.primaryPurple,
                          title: const Text('Gentle Wellness Notifications'),
                          subtitle: const Text(
                            'Privacy-safe reminders without sensitive details on lock screens.',
                          ),
                          onChanged: (v) =>
                              setState(() => _notificationsEnabled = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const DisclaimerBanner(),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: widget.isInitialSetup
                        ? 'Save & Start Initial Check-In'
                        : 'Save Profile Changes',
                    isLoading: isLoading,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
