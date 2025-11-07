import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/food_item.dart';
import 'state/calories_provider.dart';
import 'custom_add_page.dart';
import 'calorie_scanner.dart'; // step 5

class CaloriesPage extends StatelessWidget {
  const CaloriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaloriesProvider>();
    final today = DateTime.now();
    final total = provider.totalForDate(today);

    Widget mealCard(String title, MealType meal) {
      final entries = provider.byMealForDate(meal, today);
      final kcal = entries.fold(0, (s, e) => s + e.calories);
      return Card(
        color: const Color(0xFF1D1541),
        child: ListTile(
          title: Text(title, style: const TextStyle(color: Colors.white)),
          subtitle: Text(
            "$kcal kcal",
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.white70),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _MealDetails(title: title, meal: meal),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Calories"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomAddPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.photo_camera),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalorieScanner()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: const Color(0xFF1D1541),
              child: ListTile(
                title: const Text(
                  "Today’s total",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  "$total kcal",
                  style: const TextStyle(color: Colors.white70, fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 12),
            mealCard("Breakfast", MealType.breakfast),
            mealCard("Lunch", MealType.lunch),
            mealCard("Dinner", MealType.dinner),
            mealCard("Snacks", MealType.snack),
          ],
        ),
      ),
    );
  }
}

class _MealDetails extends StatelessWidget {
  final String title;
  final MealType meal;

  const _MealDetails({required this.title, required this.meal});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaloriesProvider>();
    final list = provider.byMealForDate(meal, DateTime.now());
    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(title),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (_, i) {
          final f = list[i];
          return Dismissible(
            key: ValueKey(f.id),
            background: Container(color: Colors.red),
            onDismissed: (_) => provider.remove(f.id),
            child: Card(
              color: const Color(0xFF1D1541),
              child: ListTile(
                title: Text(
                  f.name,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  "${f.calories} kcal",
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemCount: list.length,
      ),
    );
  }
}
