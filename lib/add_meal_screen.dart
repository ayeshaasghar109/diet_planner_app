import 'package:flutter/material.dart';
import 'food_database_screen.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({Key? key}) : super(key: key);

  @override
  _AddMealScreenState createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  String _selectedMealSlot = 'Breakfast';
  int _totalCaloriesLogged = 0;
  final int _targetLimit = 1500;

  // Global dynamic mutable array representing library base (FR4)
  final List<Map<String, dynamic>> _servingDatabase = [
    {'name': 'Whole Milk', 'unit': 'Glass', 'baseCalories': 150, 'subtitle': '150 kcal • Glass'},
    {'name': 'White Steamed Rice', 'unit': 'Bowl', 'baseCalories': 205, 'subtitle': '205 kcal • Bowl'},
    {'name': 'Grilled Chicken', 'unit': 'Plate', 'baseCalories': 290, 'subtitle': '290 kcal • Plate'},
  ];

  final List<Map<String, dynamic>> _userDailyLog = [];

  void _showPortionLogSheet(Map<String, dynamic> foodItem) {
    double servingQuantity = 1.0;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F3641),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            int currentCalculation = (foodItem['baseCalories'] * servingQuantity).round();
            return Padding(
              padding: const EdgeInsets.all(28.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(foodItem['name'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Servings (${foodItem['unit']}):', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      Row(
                        children: [
                          IconButton(icon: const Icon(Icons.remove_circle, color: Color(0xFF1ABC9C)), onPressed: () => servingQuantity > 0.5 ? setModalState(() => servingQuantity -= 0.5) : null),
                          Text('$servingQuantity', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.add_circle, color: Color(0xFF1ABC9C)), onPressed: () => setModalState(() => servingQuantity += 0.5)),
                        ],
                      )
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Combined Impact:', style: TextStyle(color: Colors.white70)),
                      Text('$currentCalculation kcal', style: const TextStyle(color: Colors.redAccent, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1ABC9C), minimumSize: const Size(double.infinity, 48)),
                    onPressed: () {
                      setState(() {
                        _userDailyLog.insert(0, {'name': '${foodItem['name']} ($servingQuantity ${foodItem['unit']})', 'calories': currentCalculation, 'slot': _selectedMealSlot});
                        _totalCaloriesLogged += currentCalculation;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Log Entry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int remaining = _targetLimit - _totalCaloriesLogged;
    return Scaffold(
      backgroundColor: const Color(0xFF111E25), // Midnight theme background
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1ABC9C),
        child: const Icon(Icons.add_to_photos, color: Colors.white),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => FoodDatabaseScreen(onFoodAdded: (f) => setState(() => _servingDatabase.add(f))))),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Dynamic Micro Dashboard
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFF1F3641), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _metricText('Target', '$_targetLimit'),
                    _metricText('Logged', '$_totalCaloriesLogged'),
                    _metricText('Remains', '${remaining < 0 ? 0 : remaining}', color: const Color(0xFF1ABC9C)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedMealSlot,
                dropdownColor: const Color(0xFF1F3641),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(filled: true, fillColor: Color(0xFF1F3641), border: InputBorder.none),
                items: ['Breakfast', 'Lunch', 'Dinner', 'Snack'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _selectedMealSlot = v!),
              ),
              const SizedBox(height: 16),
              const Text('Tap Library Item to Track Quantity:', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // FIXED HEIGHT BLOCK FOR THE SELECTION MODULE
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _servingDatabase.length,
                  itemBuilder: (context, index) {
                    final item = _servingDatabase[index];
                    return Card(
                      color: const Color(0xFF1F3641),
                      child: ListTile(
                        title: Text(item['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(item['subtitle'], style: const TextStyle(color: Colors.grey)),
                        trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF1ABC9C)),
                        onTap: () => _showPortionLogSheet(item),
                      ),
                    );
                  },
                ),
              ),
              const Divider(color: Colors.white12, height: 24),
              const Text('Active Intake Feed:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // FIXED CONTROL LAYER PREVENTING TEXT COVERING ERRORS
              Expanded(
                child: _userDailyLog.isEmpty
                    ? const Center(child: Text('No macro objects processed yet.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _userDailyLog.length,
                  itemBuilder: (context, index) {
                    final logged = _userDailyLog[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(color: const Color(0xFF16A085).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.done_all, color: Color(0xFF2ECC71)),
                        title: Text(logged['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                        subtitle: Text(logged['slot'], style: const TextStyle(color: Colors.grey)),
                        trailing: Text('+${logged['calories']} kcal', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricText(String lbl, String val, {Color color = Colors.white}) {
    return Column(children: [Text(lbl, style: const TextStyle(color: Colors.grey, fontSize: 12)), const SizedBox(height: 4), Text(val, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16))]);
  }
}