import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  // Mock weight tracking entries over 5 weeks (FR7)
  final List<double> weightHistory = const [58.5, 57.2, 56.4, 55.8, 55.0];
  final List<String> weeks = const ["Wk 1", "Wk 2", "Wk 3", "Wk 4", "Today"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111E25),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Analytics Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const Text('Weekly biometric progress log', style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 24),

              // CUSTOM GRAPH VISUALIZATION BAR CONTAINER (F4 / FR7)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1F3641), Color(0xFF142630)]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Weight Over Time (kg)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Icon(Icons.trending_down, color: Color(0xFF2ECC71)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(weightHistory.length, (index) {
                        double normalizedHeight = (weightHistory[index] - 50) * 12; // Scale visually
                        return Column(
                          children: [
                            Text('${weightHistory[index]}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                            const SizedBox(height: 8),
                            Container(
                              width: 30,
                              height: normalizedHeight.clamp(40.0, 160.0),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF1ABC9C), Color(0xFF16A085)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(weeks[index], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Informative Metric Cards Block
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFF1F3641), borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  children: [
                    Icon(Icons.stars, color: Colors.amber, size: 36),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Weight Loss', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('3.5 kg eliminated successfully!', style: TextStyle(color: Color(0xFF1ABC9C))),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
