import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/calories_provider.dart';
import 'models/food_item.dart';

class BreakfastPage extends StatelessWidget {
  const BreakfastPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaloriesProvider>();
    final items = provider.byMealForDate(MealType.breakfast, DateTime.now());
    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Breakfast"),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final f = items[i];
          return ListTile(
            title: Text(f.name, style: const TextStyle(color: Colors.white)),
            subtitle: Text(
              "${f.calories} kcal",
              style: const TextStyle(color: Colors.white70),
            ),
          );
        },
      ),
    );
  }
}
