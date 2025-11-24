import 'package:flutter/material.dart';
import '../db/db_helper.dart';

///screen to view saved plan with date or name
class ViewPlanScreen extends StatefulWidget {
  const ViewPlanScreen({super.key});
  @override
  State<ViewPlanScreen> createState() => _ViewPlanScreenState();
}

class _ViewPlanScreenState extends State<ViewPlanScreen> {
  final dateCtrl = TextEditingController(); /// search input
  List<Map<String, dynamic>> _filtered = []; /// filtered list of plans
  String result = ''; /// detailed result text
  String _mode = 'date'; /// search mode: 'date' or 'name'

  @override
  void initState() {
    super.initState();
    _loadAll(); /// load all plans initially
  }

  /// loads all plans for searching
  Future<void> _loadAll() async {
    final all = await DBHelper.instance.getAllPlans();
    _filtered = all.map((p) => {
      'id': p.id,
      'name': p.name,
      'date': p.date,
      'target': p.target,
      'total': p.total
    }).toList();
    setState(() {});
  }

  /// live search based on selected mode
  void _liveFilter(String input) {
    input = input.trim().toLowerCase();

    if (input.isEmpty) {
      setState(() => _filtered = []);
      return;
    }

    DBHelper.instance.getAllPlans().then((all) {
      final matches = all.where((p) {
        if (_mode == 'date') {
          return p.date.toLowerCase().contains(input);
        } else {
          return p.name.toLowerCase().contains(input);
        }
      }).toList();

      setState(() {
        _filtered = matches.map((p) => {
          'id': p.id,
          'name': p.name,
          'date': p.date,
          'target': p.target,
          'total': p.total
        }).toList();
      });
    });
  }

  /// show full plan details when tapped
  Future<void> _showDetails(int planId) async {
    final detail = await DBHelper.instance.getPlanWithItems(planId);
    if (detail == null) {
      setState(() { result = 'No details.'; });
      return;
    }

    final plan = detail['plan'];
    final items = detail['items'] as List;

    final buffer = StringBuffer();
    buffer.writeln('Plan: ${plan.name}');
    buffer.writeln(
        'Target: \$${plan.target.toStringAsFixed(2)}  '
            'Total: \$${plan.total.toStringAsFixed(2)}'
    );
    buffer.writeln('Items:');

    for (var it in items) {
      buffer.writeln(' - ${it['food_name']} x ${it['quantity']} '
          '(@ \$${(it['price'] as num).toDouble().toStringAsFixed(2)})');
    }

    setState(() { result = buffer.toString(); });
  }

  /// ui elements
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('View Plans')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [

          /// search mode dropdown
          Row(
            children: [
              const Text("Search by:  "),
              DropdownButton<String>(
                value: _mode,
                items: const [
                  DropdownMenuItem(value: 'date', child: Text("Date")),
                  DropdownMenuItem(value: 'name', child: Text("Plan Name")),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _mode = v;
                    dateCtrl.clear();
                    _filtered = [];
                    result = '';
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 10),

          /// search input bar
          TextField(
            controller: dateCtrl,
            decoration: InputDecoration(
              labelText: _mode == 'date'
                  ? 'Search date (YYYY-MM-DD)'
                  : 'Search plan name',
            ),
            onChanged: _liveFilter,
          ),

          const SizedBox(height: 12),

          /// search result list
          Expanded(
            child: ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final p = _filtered[i];
                return Card(
                  child: ListTile(
                    title: Text(p['name']),
                    subtitle: Text(
                        '${p['date']} • '
                            'Target: \$${p['target'].toStringAsFixed(2)} '
                            '• Total: \$${p['total'].toStringAsFixed(2)}'
                    ),
                    onTap: () => _showDetails(p['id']),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          /// full plan details
          Expanded(child: SingleChildScrollView(child: Text(result))),

        ]),
      ),
    );
  }
}
