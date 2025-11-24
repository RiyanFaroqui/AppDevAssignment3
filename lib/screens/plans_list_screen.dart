import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';
import '../models/plan.dart';
import 'edit_food_plan_screen.dart';
import 'view_plan_screen.dart';

/// screen to show saved plans
class PlansListScreen extends StatefulWidget {
  const PlansListScreen({super.key});
  @override
  State<PlansListScreen> createState() => _PlansListScreenState();
}

class _PlansListScreenState extends State<PlansListScreen> {
  List<Plan> _plans = []; /// list of plans from the db

  @override
  void initState() {
    super.initState();
    _load(); /// loads plans on screen startup
  }

  /// fetch all plans from the db
  Future<void> _load() async {
    _plans = await DBHelper.instance.getAllPlans();
    setState(() {});
  }

  /// deleted plan and reloads the list
  Future<void> _deletePlan(Plan p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete plan?'),
        content: Text('Delete "${p.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await DBHelper.instance.deletePlan(p.id!);
      await _load();
    }
  }

  /// ui elements
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Plans'),
        actions: [
          /// search icon opens viewplanscreen
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ViewPlanScreen()),
              );
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          itemCount: _plans.length,
          itemBuilder: (c, i) {
            final p = _plans[i];

            final dateLabel = DateFormat.yMMMMd()
                .format(DateFormat('yyyy-MM-dd').parse(p.date));

            return Card(
              child: ListTile(
                title: Text(p.name),
                subtitle: Text(
                    '$dateLabel • Target: \$${p.target.toStringAsFixed(2)} • Total: \$${p.total.toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      PlanEditorScreen(editPlanId: p.id)));
                          await _load();
                        }),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deletePlan(p)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
