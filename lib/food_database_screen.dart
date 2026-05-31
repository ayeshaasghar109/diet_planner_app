import 'package:flutter/material.dart';

class FoodDatabaseScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onFoodAdded;
  const FoodDatabaseScreen({Key? key, required this.onFoodAdded}) : super(key: key);

  @override
  _FoodDatabaseScreenState createState() => _FoodDatabaseScreenState();
}

class _FoodDatabaseScreenState extends State<FoodDatabaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _calorieController = TextEditingController();
  final _proteinController = TextEditingController();
  String _selectedCategory = 'Proteins';

  void _submitNewFood() {
    if (!_formKey.currentState!.validate()) return;

    final newFood = {
      'name': _nameController.text,
      'unit': 'Serving',
      'baseCalories': int.parse(_calorieController.text),
      'subtitle': '${_calorieController.text} kcal • ${_proteinController.text}g Protein • $_selectedCategory',
    };

    widget.onFoodAdded(newFood);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: const Color(0xFF16A085), content: Text('${_nameController.text} added to Database!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111E25), // Rich Midnight Background
      appBar: AppBar(
        title: const Text('Expand Food Database', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0F2027),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Contribute Custom Nutritional Items', style: TextStyle(color: Color(0xFF1ABC9C), fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFF1F3641), borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Food Name', labelStyle: TextStyle(color: Colors.grey)),
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter a name' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _calorieController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Calories (kcal)', labelStyle: TextStyle(color: Colors.grey)),
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter calories' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _proteinController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Protein Content (g)', labelStyle: TextStyle(color: Colors.grey)),
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter protein grams' : null,
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      dropdownColor: const Color(0xFF1F3641),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: Colors.grey)),
                      items: ['Proteins', 'Carbs', 'Dairy', 'Fruits', 'Veggies']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1ABC9C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _submitNewFood,
                child: const Text('Save Global Database Item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}