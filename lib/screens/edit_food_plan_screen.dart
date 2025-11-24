import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';
import '../models/food_item.dart';
import '../models/plan.dart';

///screen for adding or editing a food plan
class PlanEditorScreen extends StatefulWidget {
  final int? editPlanId; // null, create new
  const PlanEditorScreen({super.key, this.editPlanId});

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  final _nameCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  double _target = 20.0;
  List<FoodItem> _foods = []; ///list of food
  final Map<int,int> _quantities = {}; /// foodid qty

  @override
  void initState() {
    super.initState();
    _loadFoods();
    ///populate the feild if editing
    if (widget.editPlanId != null) _loadPlan(widget.editPlanId!);
  }

  /// loads food items
  Future<void> _loadFoods() async {
    _foods = await DBHelper.instance.getFoods();
    setState(() {});
  }

  /// loads plans with food items
  Future<void> _loadPlan(int planId) async {
    final data = await DBHelper.instance.getPlanWithItems(planId);
    if (data == null) return;
    final Plan plan = data['plan'] as Plan;
    final List items = data['items'] as List;
    _nameCtrl.text = plan.name;
    _selectedDate = DateFormat('yyyy-MM-dd').parse(plan.date);
    _target = plan.target;
    _quantities.clear();
    for (var it in items) {
      _quantities[it['food_id'] as int] = it['quantity'] as int;
    }
    setState(() {});
  }

  ///calcualtes the total
  double get _currentTotal {
    double s = 0.0;
    for (var entry in _quantities.entries) {
      final f = _foods.firstWhere((x) => x.id == entry.key, orElse: () => FoodItem(id: entry.key, name: 'Unknown', price: 0.0));
      s += f.price * entry.value;
    }
    return s;
  }

  /// changes the quantity of items
  void _changeQty(int foodId, int delta) {
    setState(() {
      final newQ = (_quantities[foodId] ?? 0) + delta;
      if (newQ <= 0) _quantities.remove(foodId);
      else _quantities[foodId] = newQ;
    });
  }

  ///date picker
  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) setState(() => _selectedDate = d);
  }

  ///saves plan, does error checking
  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter plan name')));
      return;
    }
    if (_quantities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }

    /// plan object
    final plan = Plan(
      id: widget.editPlanId,
      name: name,
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      target: _target,
      total: _currentTotal,
    );

    ///confirmation messages
    if (widget.editPlanId == null) {
      await DBHelper.instance.insertPlan(plan, _quantities);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan created')));
    } else {
      await DBHelper.instance.updatePlan(widget.editPlanId!, plan, _quantities);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan updated')));
    }
    Navigator.pop(context, true);
  }

  /// ui elements
  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat.yMMMMd().format(_selectedDate);
    return Scaffold(
      appBar: AppBar(title: Text(widget.editPlanId == null ? 'Create Plan' : 'Edit Plan')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Plan name')),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Date: $dateLabel'),
            ElevatedButton(onPressed: _pickDate, child: const Text('Pick Date')),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Target: '),
            const SizedBox(width: 8),
            Expanded(child: TextFormField(initialValue: _target.toStringAsFixed(2), keyboardType: TextInputType.numberWithOptions(decimal: true), onChanged: (v) { _target = double.tryParse(v) ?? _target; })),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: _foods.isEmpty
                ? const Center(child: Text('No foods loaded'))
                : ListView.builder(
                itemCount: _foods.length,
                itemBuilder: (c, i) {
                  final f = _foods[i];
                  final qty = _quantities[f.id] ?? 0;
                  return Card(
                    child: ListTile(
                      title: Text(f.name),
                      subtitle: Text('\$${f.price.toStringAsFixed(2)}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: const Icon(Icons.remove), onPressed: () => _changeQty(f.id!, -1)),
                        Text(qty.toString()),
                        IconButton(icon: const Icon(Icons.add), onPressed: () => _changeQty(f.id!, 1)),
                      ]),
                    ),
                  );
                }),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total: \$${_currentTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ]),
          if (_currentTotal > _target) Padding(padding: const EdgeInsets.only(top: 8.0), child: Text('Warning: total exceeds target!', style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ]),
      ),
    );
  }
}
