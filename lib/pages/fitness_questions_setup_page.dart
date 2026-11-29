
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_app/services/auth_service.dart';

class FitnessSetupQuestionsPage extends StatefulWidget {
  const FitnessSetupQuestionsPage({super.key});

  @override
  State<FitnessSetupQuestionsPage> createState() =>
      _FitnessSetupQuestionsPageState();
}

class _FitnessSetupQuestionsPageState
    extends State<FitnessSetupQuestionsPage> {
  int _currentQuestionIndex = 0;
  bool _isSaving = false;

  String? _fitnessGoal;
  String? _gender;
  String? _activityLevel;

  final AuthService _authService = AuthService();

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _currentWeightController =
      TextEditingController();
  final TextEditingController _targetWeightController =
      TextEditingController();

  static const Color primaryGreen = Color(0xFF55B76A);

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _currentWeightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String get _questionTitle {
    switch (_currentQuestionIndex) {
      case 0:
        return 'What is your fitness goal?';
      case 1:
        return 'How old are you?';
      case 2:
        return 'What is your gender?';
      case 3:
        return 'What is your height?';
      case 4:
        return 'What is your current weight?';
      case 5:
        return 'What is your target weight?';
      case 6:
        return 'How active are you?';
      default:
        return 'Your fitness profile';
    }
  }

  Future<void> _handleNext() async {
    if (_isSaving) return;

    switch (_currentQuestionIndex) {
      case 0:
        if (_fitnessGoal == null) {
          _showMessage('Please select your fitness goal.');
          return;
        }
        break;

      case 1:
        final age = int.tryParse(_ageController.text.trim());
        if (age == null || age < 1 || age > 120) {
          _showMessage('Please enter a valid age between 1 and 120.');
          return;
        }
        break;

      case 2:
        if (_gender == null) {
          _showMessage('Please select your gender.');
          return;
        }
        break;

      case 3:
        final height = double.tryParse(_heightController.text.trim());
        if (height == null || height <= 0 || height > 300) {
          _showMessage('Please enter a valid height in centimeters.');
          return;
        }
        break;

      case 4:
        final weight =
            double.tryParse(_currentWeightController.text.trim());
        if (weight == null || weight <= 0 || weight > 500) {
          _showMessage('Please enter a valid current weight in kg.');
          return;
        }
        break;

      case 5:
        final weight =
            double.tryParse(_targetWeightController.text.trim());
        if (weight == null || weight <= 0 || weight > 500) {
          _showMessage('Please enter a valid target weight in kg.');
          return;
        }
        break;

      case 6:
        if (_activityLevel == null) {
          _showMessage('Please select your activity level.');
          return;
        }

        setState(() => _isSaving = true);

        try {
          await _authService.saveFitnessProfile(
            fitnessGoal: _fitnessGoal!,
            age: int.parse(_ageController.text.trim()),
            gender: _gender!,
            heightCm: double.parse(_heightController.text.trim()),
            currentWeightKg:
                double.parse(_currentWeightController.text.trim()),
            targetWeightKg:
                double.parse(_targetWeightController.text.trim()),
            activityLevel: _activityLevel!,
          );

          if (!mounted) return;
          context.go('/homepage');
        } catch (e) {
          if (!mounted) return;
          _showMessage(
            'Could not save your fitness profile. '
            'Check your connection and Firebase settings, then try again.\n\n$e',
          );
        } finally {
          if (mounted) {
            setState(() => _isSaving = false);
          }
        }
        return;
    }

    setState(() {
      _currentQuestionIndex++;
    });
  }

  void _handleBack() {
    if (_isSaving) return;

    if (_currentQuestionIndex == 0) {
      context.pop();
      return;
    }

    setState(() {
      _currentQuestionIndex--;
    });
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: TextStyle(color: colors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: colors.surface,
        labelStyle: TextStyle(color: colors.onSurfaceVariant),
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required IconData icon,
    required String value,
    required String? groupValue,
    required ValueChanged<String> onSelected,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isSelected = groupValue == value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isSelected
            ? primaryGreen.withValues(alpha: 0.12)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? primaryGreen : colors.outlineVariant,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: RadioGroup<String>(
          groupValue: groupValue,
          onChanged: (newValue) {
            if (newValue != null) {
              onSelected(newValue);
            }
          },
          child: RadioListTile<String>(
            value: value,
            activeColor: primaryGreen,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            secondary: Icon(
              icon,
              color: isSelected ? primaryGreen : colors.onSurfaceVariant,
            ),
            title: Text(
              title,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionContent() {
    switch (_currentQuestionIndex) {
      case 0:
        return Column(
          children: [
            _buildOption(
              title: 'Lose Weight',
              icon: Icons.monitor_weight_outlined,
              value: 'Lose Weight',
              groupValue: _fitnessGoal,
              onSelected: (value) {
                setState(() => _fitnessGoal = value);
              },
            ),
            _buildOption(
              title: 'Gain Weight',
              icon: Icons.trending_up,
              value: 'Gain Weight',
              groupValue: _fitnessGoal,
              onSelected: (value) {
                setState(() => _fitnessGoal = value);
              },
            ),
            _buildOption(
              title: 'Build Muscle',
              icon: Icons.fitness_center,
              value: 'Build Muscle',
              groupValue: _fitnessGoal,
              onSelected: (value) {
                setState(() => _fitnessGoal = value);
              },
            ),
            _buildOption(
              title: 'Maintain Weight',
              icon: Icons.balance,
              value: 'Maintain Weight',
              groupValue: _fitnessGoal,
              onSelected: (value) {
                setState(() => _fitnessGoal = value);
              },
            ),
          ],
        );

      case 1:
        return _buildTextField(
          controller: _ageController,
          label: 'Age',
          hint: 'Enter your age in years',
        );

      case 2:
        return Column(
          children: [
            _buildOption(
              title: 'Female',
              icon: Icons.female,
              value: 'Female',
              groupValue: _gender,
              onSelected: (value) {
                setState(() => _gender = value);
              },
            ),
            _buildOption(
              title: 'Male',
              icon: Icons.male,
              value: 'Male',
              groupValue: _gender,
              onSelected: (value) {
                setState(() => _gender = value);
              },
            ),
            _buildOption(
              title: 'Prefer not to say',
              icon: Icons.person_outline,
              value: 'Not Prefer To Say',
              groupValue: _gender,
              onSelected: (value) {
                setState(() => _gender = value);
              },
            ),
          ],
        );

      case 3:
        return _buildTextField(
          controller: _heightController,
          label: 'Height (cm)',
          hint: 'Example: 165',
        );

      case 4:
        return _buildTextField(
          controller: _currentWeightController,
          label: 'Current weight (kg)',
          hint: 'Example: 65',
        );

      case 5:
        return _buildTextField(
          controller: _targetWeightController,
          label: 'Target weight (kg)',
          hint: 'Example: 60',
        );

      case 6:
        return Column(
          children: [
            _buildOption(
              title: 'Sedentary',
              icon: Icons.weekend_outlined,
              value: 'Sedentary',
              groupValue: _activityLevel,
              onSelected: (value) {
                setState(() => _activityLevel = value);
              },
            ),
            _buildOption(
              title: 'Lightly Active',
              icon: Icons.directions_walk,
              value: 'Lightly Active',
              groupValue: _activityLevel,
              onSelected: (value) {
                setState(() => _activityLevel = value);
              },
            ),
            _buildOption(
              title: 'Moderately Active',
              icon: Icons.directions_run,
              value: 'Moderately Active',
              groupValue: _activityLevel,
              onSelected: (value) {
                setState(() => _activityLevel = value);
              },
            ),
            _buildOption(
              title: 'Highly Active',
              icon: Icons.bolt,
              value: 'Highly Active',
              groupValue: _activityLevel,
              onSelected: (value) {
                setState(() => _activityLevel = value);
              },
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = (_currentQuestionIndex + 1) / 7;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
        leading: IconButton(
          onPressed: _isSaving ? null : _handleBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          'Set Up Your Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'YOUR FITNESS JOURNEY',
                        style: TextStyle(
                          color: primaryGreen,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${_currentQuestionIndex + 1} of 7',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: colors.surfaceContainerHighest,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: primaryGreen.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.track_changes,
                        color: primaryGreen,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _questionTitle,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tell us a little about yourself so FitTrack '
                      'can personalize your fitness journey.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _buildQuestionContent(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        primaryGreen.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentQuestionIndex == 6
                                  ? 'Save Profile'
                                  : 'Continue',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              size: 20,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
