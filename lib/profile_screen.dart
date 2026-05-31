import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController(text: "Ayesha");
  final TextEditingController _weightController = TextEditingController(text: "55");
  final TextEditingController _heightController = TextEditingController(text: "152.4");

  String _selectedGoal = 'weight loss';
  bool _isLoading = false;
  double _calculatedBMI = 23.7; // State baseline metrics
  String _bmiStatus = "Healthy";
  Color _statusColor = const Color(0xFF2ECC71);

  void _calculateMetrics() {
    double? weight = double.tryParse(_weightController.text);
    double? heightCm = double.tryParse(_heightController.text);
    if (weight != null && heightCm != null && heightCm > 0) {
      double heightM = heightCm / 100;
      setState(() {
        _calculatedBMI = double.parse((weight / (heightM * heightM)).toStringAsFixed(1));
        if (_calculatedBMI < 18.5) {
          _bmiStatus = "Underweight";
          _statusColor = Colors.orange;
        } else if (_calculatedBMI <= 24.9) {
          _bmiStatus = "Healthy Weight";
          _statusColor = const Color(0xFF2ECC71);
        } else {
          _bmiStatus = "Overweight";
          _statusColor = Colors.redAccent;
        }
      });
    }
  }

  Future<void> _syncProfileWithBackend() async {
    if (!_formKey.currentState!.validate()) return;
    _calculateMetrics();
    setState(() => _isLoading = true);

    final url = Uri.parse('http://192.168.1.12:8000/api/goals/set');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': 101,
          'goal_type': _selectedGoal == 'weight loss' ? 'loss' : _selectedGoal == 'weight gain' ? 'gain' : 'maintain',
          'target_weight': double.parse(_weightController.text),
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Color(0xFF1ABC9C), content: Text('Profile synced with SQLite Master Node!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.redAccent, content: Text('Network Sync Timeout: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1ABC9C)))
          : SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          children: [
            // Premium Welcome Block
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF1ABC9C).withOpacity(0.1),
                  child: const Icon(Icons.person, color: Color(0xFF1ABC9C), size: 30),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome back,', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                    Text(_nameController.text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                  ],
                )
              ],
            ),
            const SizedBox(height: 24),

            // HEALTHY LEVELS VISUAL GAUGE (Circular Visual Component)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  const Text('HEALTH STATUS METRIC', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2)),
                  const SizedBox(height: 24),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CircularProgressIndicator(
                          value: (_calculatedBMI / 40).clamp(0.0, 1.0),
                          strokeWidth: 14,
                          backgroundColor: Colors.grey.shade100,
                          color: _statusColor,
                        ),
                      ),
                      Column(
                        children: [
                          Text('$_calculatedBMI', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
                          const Text('BMI VALUE', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: _statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(_bmiStatus, style: TextStyle(color: _statusColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Configuration Form Box
            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Profile Name',
                        prefixIcon: const Icon(Icons.badge_outlined, color: Color(0xFF1ABC9C)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onChanged: (v) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedGoal,
                      decoration: InputDecoration(
                        labelText: 'Target Goal',
                        prefixIcon: const Icon(Icons.track_changes, color: Color(0xFF1ABC9C)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      items: ['weight loss', 'weight gain', 'maintenance']
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedGoal = val!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Weight (kg)',
                        prefixIcon: const Icon(Icons.fitness_center, color: Color(0xFF1ABC9C)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Height (cm)',
                        prefixIcon: const Icon(Icons.height, color: Color(0xFF1ABC9C)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Action Control
            GestureDetector(
              onTap: _syncProfileWithBackend,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(colors: [Color(0xFF1ABC9C), Color(0xFF16A085)]),
                ),
                child: const Center(
                  child: Text('Recalculate Health Framework', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}