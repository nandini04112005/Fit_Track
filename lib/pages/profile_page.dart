
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/auth_service.dart';
import '../services/profile_store.dart';
import 'home_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _auth = AuthService();

  Map<String, dynamic> _profile = {};
  bool _loading = true;
  bool _notificationsEnabled = true;

  User? get _user => _auth.currentUser;

  Color get _green => fitGreen;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadNotificationPreference();
  }

  Future<void> _loadProfile() async {
    final user = _user;

    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final profile = await ProfileStore.getProfile(user.uid);

      if (!mounted) return;

      setState(() {
        _profile = profile ?? {
          'name': user.displayName ?? '',
          'email': user.email ?? '',
        };
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _profile = {
          'name': user.displayName ?? '',
          'email': user.email ?? '',
        };
        _loading = false;
      });
    }
  }

  Future<void> _loadNotificationPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _notificationsEnabled =
            prefs.getBool('fittrack_notifications_enabled') ?? true;
      });
    } catch (e) {
      debugPrint('Could not load notification preference: $e');
    }
  }

  String get _name {
    final savedName = _profile['name']?.toString().trim() ?? '';

    if (savedName.isNotEmpty) return savedName;

    return _user?.displayName ??
        _user?.email?.split('@').first ??
        'FitTrack User';
  }

  Future<void> _saveName(String name) async {
    final user = _user;
    if (user == null) return;

    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      _showMessage('Please enter your name.');
      return;
    }

    try {
      await user.updateDisplayName(cleanName);

      await ProfileStore.saveProfile(user.uid, {
        'name': cleanName,
        'email': user.email ?? '',
        'updatedAt': DateTime.now().toIso8601String(),
      });

      await user.reload();

      if (!mounted) return;

      setState(() {
        _profile['name'] = cleanName;
      });

      _showMessage('Name updated successfully.');
    } catch (e) {
      _showMessage('Could not update name: $e');
    }
  }

  // PERSONAL INFORMATION
  Future<void> _editPersonalInformation() async {
    final nameController = TextEditingController(text: _name);

    try {
      final dialogRoute = DialogRoute<void>(
        context: context,
        builder: (dialogContext) {
          bool saving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Personal Information'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      initialValue: _user?.email ?? '',
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            setDialogState(() => saving = true);

                            await _saveName(nameController.text);

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      await Navigator.of(context, rootNavigator: true).push(dialogRoute);
      await dialogRoute.completed;
    } finally {
      nameController.dispose();
    }
  }

  // FITNESS GOALS
  Future<void> _editFitnessGoals() async {
    final goalController = TextEditingController(
      text: _profile['fitnessGoal']?.toString() ?? '',
    );
    final ageController = TextEditingController(
      text: _profile['age']?.toString() ?? '',
    );
    final heightController = TextEditingController(
      text: _profile['heightCm']?.toString() ?? '',
    );
    final weightController = TextEditingController(
      text: _profile['currentWeightKg']?.toString() ?? '',
    );
    final targetController = TextEditingController(
      text: _profile['targetWeightKg']?.toString() ?? '',
    );
    final genderController = TextEditingController(
      text: _profile['gender']?.toString() ?? '',
    );
    final activityController = TextEditingController(
      text: _profile['activityLevel']?.toString() ?? '',
    );

    try {
      final dialogRoute = DialogRoute<void>(
        context: context,
        builder: (dialogContext) {
          bool saving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Fitness Goals'),
                content: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _editField(goalController, 'Fitness goal'),
                        _editField(ageController, 'Age', number: true),
                        _editField(genderController, 'Gender'),
                        _editField(
                          heightController,
                          'Height (cm)',
                          number: true,
                        ),
                        _editField(
                          weightController,
                          'Current weight (kg)',
                          number: true,
                        ),
                        _editField(
                          targetController,
                          'Target weight (kg)',
                          number: true,
                        ),
                        _editField(activityController, 'Activity level'),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            final age =
                                int.tryParse(ageController.text.trim());
                            final height =
                                double.tryParse(heightController.text.trim());
                            final weight =
                                double.tryParse(weightController.text.trim());
                            final target =
                                double.tryParse(targetController.text.trim());

                            if (goalController.text.trim().isEmpty ||
                                age == null ||
                                age < 1 ||
                                height == null ||
                                height <= 0 ||
                                weight == null ||
                                weight <= 0 ||
                                target == null ||
                                target <= 0 ||
                                genderController.text.trim().isEmpty ||
                                activityController.text.trim().isEmpty) {
                              _showMessage(
                                'Please enter valid fitness details.',
                              );
                              return;
                            }

                            final user = _user;
                            if (user == null) return;

                            setDialogState(() => saving = true);

                            try {
                              await ProfileStore.saveProfile(user.uid, {
                                'fitnessGoal': goalController.text.trim(),
                                'age': age,
                                'gender': genderController.text.trim(),
                                'heightCm': height,
                                'currentWeightKg': weight,
                                'targetWeightKg': target,
                                'activityLevel':
                                    activityController.text.trim(),
                                'onboardingCompleted': true,
                                'updatedAt':
                                    DateTime.now().toIso8601String(),
                              });

                              if (!mounted) return;

                              await _loadProfile();

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);
                              _showMessage('Fitness profile updated.');
                            } catch (e) {
                              if (dialogContext.mounted) {
                                setDialogState(() => saving = false);
                              }

                              _showMessage('Could not save profile: $e');
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      await Navigator.of(context, rootNavigator: true).push(dialogRoute);
      await dialogRoute.completed;
    } finally {
      goalController.dispose();
      ageController.dispose();
      heightController.dispose();
      weightController.dispose();
      targetController.dispose();
      genderController.dispose();
      activityController.dispose();
    }
  }

  Widget _editField(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // NOTIFICATIONS
  Future<void> _showNotifications() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool enabled = _notificationsEnabled;
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Notifications'),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable notifications'),
                subtitle: const Text(
                  'Save your notification preference.',
                ),
                value: enabled,
                activeThumbColor: _green,
                onChanged: saving
                    ? null
                    : (value) async {
                        setDialogState(() => saving = true);

                        try {
                          final prefs =
                              await SharedPreferences.getInstance();

                          await prefs.setBool(
                            'fittrack_notifications_enabled',
                            value,
                          );

                          if (!dialogContext.mounted) return;

                          setDialogState(() {
                            enabled = value;
                            saving = false;
                          });

                          if (mounted) {
                            setState(() {
                              _notificationsEnabled = value;
                            });
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            setDialogState(() => saving = false);
                          }

                          _showMessage(
                            'Could not update notification preference.',
                          );
                        }
                      },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // SETTINGS
  void _showSettings() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Appearance'),
          content: Consumer<ThemeProvider>(
            builder: (context, theme, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _themeOption(
                    title: 'System default',
                    icon: Icons.phone_android,
                    selected: theme.themeMode == ThemeMode.system,
                    onTap: () => theme.setThemeMode(ThemeMode.system),
                  ),
                  _themeOption(
                    title: 'Light mode',
                    icon: Icons.light_mode_outlined,
                    selected: theme.themeMode == ThemeMode.light,
                    onTap: () => theme.setThemeMode(ThemeMode.light),
                  ),
                  _themeOption(
                    title: 'Dark mode',
                    icon: Icons.dark_mode_outlined,
                    selected: theme.themeMode == ThemeMode.dark,
                    onTap: () => theme.setThemeMode(ThemeMode.dark),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Widget _themeOption({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: _green),
      title: Text(title),
      trailing: selected
          ? Icon(Icons.check_circle, color: _green)
          : Icon(Icons.circle_outlined, color: colors.outline),
      onTap: onTap,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // SIGN OUT
  Future<void> _signOut() async {
    try {
      await _auth.signOut();

      if (!mounted) return;

      context.go('/');
    } catch (e) {
      _showMessage('Sign-out failed: $e');
    }
  }

  // PROFILE OPTION CARD
  Widget _profileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 9,
        ),
        leading: Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: _green),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: colors.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_loading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'My Profile',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          // PROFILE HEADER
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 25,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _green.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: _green.withValues(alpha: 0.14),
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: _green,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _user?.email ?? 'Guest account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _green.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'FITTRACK MEMBER',
                    style: TextStyle(
                      color: _green,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'ACCOUNT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.3,
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 12),

          _profileTile(
            icon: Icons.person_outline,
            title: 'Personal Information',
            subtitle: 'View and edit your name and email',
            onTap: _editPersonalInformation,
          ),

          _profileTile(
            icon: Icons.flag_outlined,
            title: 'Fitness Goals',
            subtitle: 'View and edit your fitness details',
            onTap: _editFitnessGoals,
          ),

          const SizedBox(height: 18),

          Text(
            'PREFERENCES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.3,
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 12),

          _profileTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: _notificationsEnabled
                ? 'Notifications enabled'
                : 'Notifications disabled',
            onTap: _showNotifications,
          ),

          _profileTile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Light, dark or system theme',
            onTap: _showSettings,
          ),

          const SizedBox(height: 22),

          OutlinedButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(
                color: colors.error.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          const SizedBox(height: 15),

          Center(
            child: Text(
              'FITTRACK • Your fitness journey',
              style: TextStyle(
                fontSize: 11,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
