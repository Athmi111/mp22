import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'models/food_item.dart';
import 'state/calories_provider.dart';

class CustomAddPage extends StatefulWidget {
  const CustomAddPage({super.key});

  @override
  State<CustomAddPage> createState() => _CustomAddPageState();
}

class _CustomAddPageState extends State<CustomAddPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _cal = TextEditingController();
  MealType _meal = MealType.lunch;

  @override
  void dispose() {
    _name.dispose();
    _cal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaloriesProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Add food"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cal,
                decoration: const InputDecoration(labelText: "Calories (kcal)"),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (int.tryParse(v ?? '') == null) ? "Enter a number" : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MealType>(
                initialValue: _meal,
                onChanged: (v) => setState(() => _meal = v ?? MealType.lunch),
                items: MealType.values
                    .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                    .toList(),
                decoration: const InputDecoration(labelText: "Meal"),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  child: const Text("Save"),
                  onPressed: () async {
                    if (_form.currentState?.validate() != true) return;
                    final uuid = const Uuid();
                    await provider.add(
                      FoodItem(
                        id: uuid.v4(),
                        name: _name.text.trim(),
                        calories: int.parse(_cal.text.trim()),
                        meal: _meal,
                        createdAt: DateTime.now(),
                      ),
                    );
                    if (mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
