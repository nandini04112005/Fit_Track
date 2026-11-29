import 'package:flutter/material.dart';
import '../services/daily_intake_service.dart';

class WaterTrackingPage extends StatefulWidget {
  const WaterTrackingPage({super.key});

  @override
  State<WaterTrackingPage> createState() =>
      _WaterTrackingPageState();
}

class _WaterTrackingPageState extends State<WaterTrackingPage> {
  static const int dailyGoal = 2000;

  final TextEditingController _amountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    DailyIntakeService.initialize();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> addWater(int amount) async {
    final current = DailyIntakeService.waterMl.value;

    if (current + amount < 0) return;

    if (current + amount > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum daily entry is 10,000 ml.'),
        ),
      );
      return;
    }

    await DailyIntakeService.setWater(current + amount);
  }

  Future<void> _addCustomWater() async {
    final amount = int.tryParse(
      _amountController.text.trim(),
    );

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid water quantity in ml.'),
        ),
      );
      return;
    }

    final current = DailyIntakeService.waterMl.value;

    if (current + amount > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daily water entry cannot exceed 10,000 ml.'),
        ),
      );
      return;
    }

    await addWater(amount);
    _amountController.clear();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _showManualEntry() {
    _amountController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add water manually'),
          content: TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantity in ml',
              hintText: 'Example: 350',
              suffixText: 'ml',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: _addCustomWater,
              child: const Text('Add water'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Tracker'),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: DailyIntakeService.waterMl,
        builder: (context, waterMl, child) {
          final progress =
              (waterMl / dailyGoal).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Stay hydrated throughout your day.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.water_drop,
                      size: 70,
                      color: Color(0xFF459DDE),
                    ),
                    const SizedBox(height: 15),

                    Text(
                      '$waterMl ml',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'of $dailyGoal ml daily goal',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 22),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor:
                            colors.surfaceContainerHighest,
                        color: const Color(0xFF459DDE),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      '${(progress * 100).round()}% completed',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Quick Add Water',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [150, 250, 500, 750].map((amount) {
                  return ElevatedButton(
                    onPressed: () => addWater(amount),
                    child: Text('$amount ml'),
                  );
                }).toList(),
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: _showManualEntry,
                icon: const Icon(Icons.edit),
                label: const Text('Enter quantity manually'),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: waterMl >= 250
                    ? () => addWater(-250)
                    : null,
                icon: const Icon(Icons.undo),
                label: const Text('Undo 250 ml'),
              ),

              const SizedBox(height: 10),

              TextButton(
                onPressed: waterMl > 0
                    ? () => DailyIntakeService.setWater(0)
                    : null,
                child: const Text('Reset today'),
              ),
            ],
          );
        },
      ),
    );
  }
}
