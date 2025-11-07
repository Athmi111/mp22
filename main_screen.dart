import 'package:flutter/material.dart';
import 'package:mp/blank_page.dart';
import 'package:mp/breakfast_page.dart';
import 'package:mp/lunch_page.dart';
import 'package:mp/dinner_page.dart';
import 'package:mp/custom_add_page.dart';
import 'package:mp/calorie_details_page.dart';

// ✅ New: import the calories overview page
import 'package:mp/calories_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Tracks the selected tab

  // Use IndexedStack to preserve page state when switching tabs
  final List<Widget> _pages = const <Widget>[
    HomeScreenContent(),
    BlankPage(), // AI page (placeholder)
    CaloriesPage(), // ✅ Calories tab
  ];

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF140D2F),
        unselectedItemColor: Colors.white54,
        selectedItemColor: const Color(0xFFFF6FD8),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_alt),
            label: 'AI',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'Cal'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// The content of the original main page, now as a separate widget
class HomeScreenContent extends StatelessWidget {
  const HomeScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    // Placeholder data - you would connect this to a state management solution
    final int caloriesConsumed = 1250;
    final int calorieGoal = 2000;
    final int proteinGrams = 80;
    final int carbGrams = 150;
    final int fatGrams = 60;
    final List<Map<String, String>> mealPlan = [
      {'meal': 'Breakfast', 'recipe': 'Oatmeal with berries'},
      {'meal': 'Lunch', 'recipe': 'Grilled chicken salad'},
      {'meal': 'Dinner', 'recipe': 'Spaghetti with meatballs'},
    ];

    final double progress = (calorieGoal > 0)
        ? (caloriesConsumed / calorieGoal).clamp(0.0, 1.0)
        : 0.0;

    return SafeArea(
      child: Stack(
        children: [
          // Top pink/purple blob
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6FD8), Color(0xFF3813C2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(250),
                  topRight: Radius.circular(150),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row with Greeting and Notifications
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Hello, User",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () {
                          // Action for notification icon
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Daily Progress Card
                  _buildDailyProgressCard(
                    context,
                    caloriesConsumed,
                    calorieGoal,
                    progress,
                  ),
                  const SizedBox(height: 20),

                  // Quick Add Section
                  _buildQuickAddSection(context),
                  const SizedBox(height: 20),

                  // Today's Meal Plan Section
                  _buildMealPlanSection(context, mealPlan),
                  const SizedBox(height: 20),

                  // Today's Macros Section
                  _buildMacrosSection(proteinGrams, carbGrams, fatGrams),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyProgressCard(
    BuildContext context,
    int caloriesConsumed,
    int calorieGoal,
    double progress,
  ) {
    final percent = (calorieGoal > 0)
        ? ((caloriesConsumed / calorieGoal) * 100)
              .clamp(0, 100)
              .toStringAsFixed(0)
        : '0';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CalorieDetailsPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF3813C2).withOpacity(0.5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFF6FD8),
                    ),
                  ),
                  Center(
                    child: Text(
                      "$percent%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Daily Calories",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  "$caloriesConsumed / $calorieGoal kcal",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Add",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildQuickAddButton(context, "Water", Icons.local_drink, () {
              // Action for adding water
            }),
            _buildQuickAddButton(context, "Snack", Icons.fastfood, () {
              // Action for adding a snack
            }),
            _buildQuickAddButton(context, "Custom", Icons.add, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CustomAddPage()),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAddButton(
    BuildContext context,
    String text,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(text, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildMealPlanSection(
    BuildContext context,
    List<Map<String, String>> mealPlan,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Today's Meal Plan",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: mealPlan.map((meal) {
            return _buildMealPlanCard(context, meal['meal']!, meal['recipe']!);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMealPlanCard(BuildContext context, String meal, String recipe) {
    return GestureDetector(
      onTap: () {
        if (meal == 'Breakfast') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BreakfastPage()),
          );
        } else if (meal == 'Lunch') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LunchPage()),
          );
        } else if (meal == 'Dinner') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DinnerPage()),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(recipe, style: const TextStyle(color: Colors.white70)),
              ],
            ),
            IconButton(
              onPressed: () {
                // Action to log meal
              },
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacrosSection(int proteinGrams, int carbGrams, int fatGrams) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Today's Macros",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMacroCard("Protein", proteinGrams, "g"),
            _buildMacroCard("Carbs", carbGrams, "g"),
            _buildMacroCard("Fats", fatGrams, "g"),
          ],
        ),
      ],
    );
  }

  Widget _buildMacroCard(String name, int value, String unit) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(name, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            "$value$unit",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
