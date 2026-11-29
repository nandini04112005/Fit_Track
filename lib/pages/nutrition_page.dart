
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/daily_intake_service.dart';
import '../services/profile_store.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _Food {
  final String name;
  final double calories;
  final String unit;
  final bool per100;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double calcium;
  final double iron;

  const _Food(
    this.name,
    this.calories,
    this.unit, {
    this.per100 = true,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
    this.calcium = 0,
    this.iron = 0,
  });
}

class _NutritionPageState extends State<NutritionPage> {
  static const foods = <_Food>[
    _Food('Cooked rice', 130, 'g', protein: 2.7, carbs: 28.2, fat: 0.3, fiber: 0.4, calcium: 10, iron: 0.2),
    _Food('Idli', 58, 'piece', per100: false, protein: 2, carbs: 12, fat: 0.2, fiber: 0.5, calcium: 8, iron: 0.3),
    _Food('Dosa', 168, 'piece', per100: false, protein: 4, carbs: 25, fat: 6, fiber: 1, calcium: 15, iron: 0.8),
    _Food('Chapati', 120, 'piece', per100: false, protein: 3.5, carbs: 18, fat: 3, fiber: 2.5, calcium: 10, iron: 1),
    _Food('Wheat roti', 120, 'piece', per100: false, protein: 3.5, carbs: 18, fat: 3, fiber: 2.5, calcium: 10, iron: 1),
    _Food('Cooked dal', 116, 'g', protein: 9, carbs: 20, fat: 0.4, fiber: 7.9, calcium: 19, iron: 1.5),
    _Food('Boiled egg', 78, 'piece', per100: false, protein: 6.3, carbs: 0.6, fat: 5.3, fiber: 0, calcium: 25, iron: 0.6),
    _Food('Apple', 95, 'piece', per100: false, protein: 0.5, carbs: 25, fat: 0.3, fiber: 4.4, calcium: 11, iron: 0.2),
    _Food('Banana', 89, 'piece', per100: false, protein: 1.1, carbs: 23, fat: 0.3, fiber: 2.6, calcium: 5, iron: 0.3),
    _Food('Milk', 61, 'ml', protein: 3.2, carbs: 4.8, fat: 3.3, calcium: 120, iron: 0),
    _Food('Curd', 98, 'g', protein: 3.5, carbs: 4.7, fat: 5, fiber: 0, calcium: 121, iron: 0.1),
    _Food('Paneer', 265, 'g', protein: 18.3, carbs: 1.2, fat: 20.8, fiber: 0, calcium: 208, iron: 0.2),
    _Food('Chicken breast (cooked)', 165, 'g', protein: 31, carbs: 0, fat: 3.6, fiber: 0, calcium: 15, iron: 1),
    _Food('Potato (boiled)', 87, 'g', protein: 1.9, carbs: 20.1, fat: 0.1, fiber: 1.8, calcium: 5, iron: 0.3),
    _Food('Oats (dry)', 389, 'g', protein: 16.9, carbs: 66.3, fat: 6.9, fiber: 10.6, calcium: 54, iron: 4.7),
    _Food('Almonds', 579, 'g', protein: 21.2, carbs: 21.6, fat: 49.9, fiber: 12.5, calcium: 269, iron: 3.7),
    _Food('Peanuts', 567, 'g', protein: 25.8, carbs: 16.1, fat: 49.2, fiber: 8.5, calcium: 92, iron: 4.6),
    _Food('Sambar', 75, 'g', protein: 3.5, carbs: 10, fat: 2, fiber: 3, calcium: 30, iron: 0.8),
    _Food('Vegetable curry', 110, 'g', protein: 2.5, carbs: 12, fat: 6, fiber: 3, calcium: 35, iron: 0.8),
    _Food('Orange', 47, 'piece', per100: false, protein: 0.9, carbs: 11.8, fat: 0.1, fiber: 2.4, calcium: 40, iron: 0.1),
    _Food('Bread', 80, 'slice', per100: false, protein: 3, carbs: 15, fat: 1, fiber: 1.5, calcium: 40, iron: 0.8),
    _Food('Peanut butter', 94, 'tablespoon', per100: false, protein: 3.5, carbs: 3.2, fat: 8, fiber: 1, calcium: 8, iron: 0.3),
    _Food('Upma', 150, 'g', protein: 4, carbs: 24, fat: 4, fiber: 2, calcium: 12, iron: 0.7),
  ];

  final _quantityController = TextEditingController();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _fiberController = TextEditingController();
  final _calciumController = TextEditingController();
  final _ironController = TextEditingController();

  _Food selectedFood = foods.first;
  List<Map<String, dynamic>> entries = [];
  bool loading = true;
  String fitnessGoal = 'Maintain Weight';

  String get _today {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  String get _storageKey =>
      'fittrack_food_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}_$_today';

  double get totalCalories => _sum('calories');
  double get totalProtein => _sum('protein');
  double get totalCarbs => _sum('carbs');
  double get totalFat => _sum('fat');
  double get totalFiber => _sum('fiber');
  double get totalCalcium => _sum('calcium');
  double get totalIron => _sum('iron');

  double _sum(String key) => entries.fold<double>(
    0,
    (sum, item) => sum + ((item[key] as num?)?.toDouble() ?? 0),
  );

  Map<String, double> get targets {
    switch (fitnessGoal.toLowerCase()) {
      case 'build muscle':
      case 'muscle build':
      case 'gain weight':
        return {
          'calories': 2400,
          'protein': 120,
          'carbs': 300,
          'fat': 75,
          'fiber': 30,
          'calcium': 1000,
          'iron': 18,
        };
      case 'lose weight':
      case 'weight loss':
        return {
          'calories': 1800,
          'protein': 100,
          'carbs': 200,
          'fat': 60,
          'fiber': 30,
          'calcium': 1000,
          'iron': 18,
        };
      default:
        return {
          'calories': 2000,
          'protein': 75,
          'carbs': 250,
          'fat': 65,
          'fiber': 28,
          'calcium': 1000,
          'iron': 18,
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
    _loadGoal();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _calciumController.dispose();
    _ironController.dispose();
    super.dispose();
  }

  Future<void> _loadGoal() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final profile = await ProfileStore.getProfile(uid);
      if (!mounted) return;
      setState(() {
        fitnessGoal = profile?['fitnessGoal']?.toString() ?? 'Maintain Weight';
      });
    } catch (e) {
      debugPrint('Could not load fitness goal: $e');
    }
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (!mounted) return;

    try {
      setState(() {
        entries = raw == null
            ? []
            : (jsonDecode(raw) as List)
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList();
        loading = false;
      });
    } catch (e) {
      debugPrint('Could not read food log: $e');
      setState(() {
        entries = [];
        loading = false;
      });
    }

    await DailyIntakeService.setCalories(totalCalories);
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(entries));
    await DailyIntakeService.setCalories(totalCalories);
  }

  double _amount(_Food food, double quantity, double value) =>
      food.per100 ? value * quantity / 100 : value * quantity;

  String _format(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  Future<void> _addFood() async {
    final quantity = double.tryParse(_quantityController.text.trim());
    if (quantity == null || quantity <= 0) {
      _message('Enter a valid food quantity.');
      return;
    }

    setState(() {
      entries.insert(0, {
        'name': selectedFood.name,
        'quantity': quantity,
        'unit': selectedFood.unit,
        'calories': _amount(selectedFood, quantity, selectedFood.calories),
        'protein': _amount(selectedFood, quantity, selectedFood.protein),
        'carbs': _amount(selectedFood, quantity, selectedFood.carbs),
        'fat': _amount(selectedFood, quantity, selectedFood.fat),
        'fiber': _amount(selectedFood, quantity, selectedFood.fiber),
        'calcium': _amount(selectedFood, quantity, selectedFood.calcium),
        'iron': _amount(selectedFood, quantity, selectedFood.iron),
      });
      _quantityController.clear();
    });

    await _saveEntries();
  }

  Future<void> _addCustomFood() async {
    final name = _nameController.text.trim();
    final quantity = double.tryParse(_quantityController.text.trim());
    final calories = double.tryParse(_caloriesController.text.trim());
    final protein = double.tryParse(_proteinController.text.trim()) ?? 0;
    final carbs = double.tryParse(_carbsController.text.trim()) ?? 0;
    final fat = double.tryParse(_fatController.text.trim()) ?? 0;
    final fiber = double.tryParse(_fiberController.text.trim()) ?? 0;
    final calcium = double.tryParse(_calciumController.text.trim()) ?? 0;
    final iron = double.tryParse(_ironController.text.trim()) ?? 0;

    if (name.isEmpty || quantity == null || quantity <= 0 ||
        calories == null || calories < 0) {
      _message('Enter a food name, amount, and valid calories.');
      return;
    }

    setState(() {
      entries.insert(0, {
        'name': name,
        'quantity': quantity,
        'unit': 'g',
        'calories': calories * quantity / 100,
        'protein': protein * quantity / 100,
        'carbs': carbs * quantity / 100,
        'fat': fat * quantity / 100,
        'fiber': fiber * quantity / 100,
        'calcium': calcium * quantity / 100,
        'iron': iron * quantity / 100,
      });
    });

    await _saveEntries();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteFood(int index) async {
    setState(() => entries.removeAt(index));
    await _saveEntries();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showCustomFoodDialog() {
    _nameController.clear();
    _quantityController.clear();
    _caloriesController.clear();
    _proteinController.clear();
    _carbsController.clear();
    _fatController.clear();
    _fiberController.clear();
    _calciumController.clear();
    _ironController.clear();

    Widget field(TextEditingController controller, String label) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add custom food'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Food name'),
              ),
              field(_quantityController, 'Amount eaten (g)'),
              field(_caloriesController, 'Calories per 100 g'),
              field(_proteinController, 'Protein per 100 g (g)'),
              field(_carbsController, 'Carbs per 100 g (g)'),
              field(_fatController, 'Fat per 100 g (g)'),
              field(_fiberController, 'Fibre per 100 g (g)'),
              field(_calciumController, 'Calcium per 100 g (mg)'),
              field(_ironController, 'Iron per 100 g (mg)'),
              const Text(
                'Use the food label where available. Leave unknown nutrients blank.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _addCustomFood,
            child: const Text('Add food'),
          ),
        ],
      ),
    );
  }

  Widget _nutrientCard(String label, double consumed, double target, String unit) {
    final progress = target <= 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);
    final remaining = (target - consumed).clamp(0.0, double.infinity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${_format(consumed)} / ${_format(target)} $unit'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 5),
            Text(
              remaining == 0
                  ? 'Target reached'
                  : '${_format(remaining)} $unit remaining',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final goalTargets = targets;

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TODAY • $fitnessGoal'.toUpperCase()),
                  const SizedBox(height: 8),
                  Text(
                    '${totalCalories.round()} / ${goalTargets['calories']!.round()} kcal',
                    style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                  ),
                  LinearProgressIndicator(
                    value: (totalCalories / goalTargets['calories']!).clamp(0.0, 1.0),
                  ),
                  const SizedBox(height: 6),
                  Text('${entries.length} food items logged'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Daily nutrition targets',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Targets are general estimates. Adjust them with a qualified nutrition professional if needed.'),
          const SizedBox(height: 8),
          _nutrientCard('Protein', totalProtein, goalTargets['protein']!, 'g'),
          _nutrientCard('Carbohydrates', totalCarbs, goalTargets['carbs']!, 'g'),
          _nutrientCard('Fat', totalFat, goalTargets['fat']!, 'g'),
          _nutrientCard('Fibre', totalFiber, goalTargets['fiber']!, 'g'),
          _nutrientCard('Calcium', totalCalcium, goalTargets['calcium']!, 'mg'),
          _nutrientCard('Iron', totalIron, goalTargets['iron']!, 'mg'),
          const SizedBox(height: 18),
          Text('Log what you ate',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          DropdownButtonFormField<_Food>(
            initialValue: selectedFood,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Select food'),
            items: foods.map((food) {
              final basis = food.per100
                  ? (food.unit == 'ml' ? '100 ml' : '100 g')
                  : food.unit;
              return DropdownMenuItem(
                value: food,
                child: Text('${food.name} • ${food.calories.round()} kcal / $basis',
                    overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => selectedFood = value);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount eaten (${selectedFood.unit})',
              hintText: selectedFood.per100 ? 'Example: 150' : 'Example: 2',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _addFood,
              icon: const Icon(Icons.add),
              label: const Text('Calculate & add food'),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _showCustomFoodDialog,
              icon: const Icon(Icons.edit),
              label: const Text('Add custom food with nutrients'),
            ),
          ),
          const SizedBox(height: 12),
          Text("Today's food log",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('No food logged yet. Add your first meal above.'),
            ),
          ...entries.asMap().entries.map((entry) {
            final item = entry.value;
            final quantity = (item['quantity'] as num?)?.toDouble() ?? 0;
            final unit = item['unit']?.toString() ?? 'g';
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.restaurant)),
                title: Text(item['name']?.toString() ?? 'Food'),
                subtitle: Text(
                  '${_format(quantity)} $unit • '
                  'P ${_format((item['protein'] as num?)?.toDouble() ?? 0)}g • '
                  'C ${_format((item['carbs'] as num?)?.toDouble() ?? 0)}g • '
                  'F ${_format((item['fat'] as num?)?.toDouble() ?? 0)}g',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${((item['calories'] as num?) ?? 0).round()} kcal'),
                    IconButton(
                      onPressed: () => _deleteFood(entry.key),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Text(
            'Food nutrient values are estimates and may vary with recipe, brand, portion size and cooking method.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
