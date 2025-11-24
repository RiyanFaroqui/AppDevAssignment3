import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/plan.dart';
import 'edit_food_plan_screen.dart';
import 'plans_list_screen.dart';
import 'foods_screen.dart';

///home screen displaying all food plans
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Plan> _plans = []; /// list of plans to display

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  ///loads all plans with their items from the database
  Future<void> _loadPlans() async {
    _plans = await DBHelper.instance.getAllPlans();
    setState(() {});
  }

  /// launches plan editor screen
  Future<void> _openCreate() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanEditorScreen()));
    await _loadPlans();
  }

  /// open the food screen
  Future<void> _openManageFoods() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodsScreen()));
    await _loadPlans();
  }

  ///open the list of plans
  Future<void> _openListPlans() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const PlansListScreen()));
    await _loadPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      ///food planner banner
      appBar: AppBar(title: const Text('Food Planner')),
      body: Padding(
        ///creates visual elements
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          ElevatedButton.icon(onPressed: _openCreate, icon: const Icon(Icons.add), label: const Text('Create New Plan')),
          const SizedBox(height: 8),
          ElevatedButton.icon(onPressed: _openListPlans, icon: const Icon(Icons.list), label: const Text('View/Edit Plans')),
          const SizedBox(height: 8),
          ElevatedButton.icon(onPressed: _openManageFoods, icon: const Icon(Icons.fastfood), label: const Text('Manage Food Items')),
          const SizedBox(height: 24),
          const Text('Tip: Plans are saved with a name and date, and each plan stores quantities per food item.'),
        ]),
      ),
    );
  }
}
