import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/food_item.dart';
import 'add_food_screen.dart';

/// screen to display the food items and allow crud operations
class FoodsScreen extends StatefulWidget {
  const FoodsScreen({super.key});
  @override
  State<FoodsScreen> createState() => _FoodsScreenState();
}

class _FoodsScreenState extends State<FoodsScreen> {
  List<FoodItem> _foods = [];      // all foods from DB
  List<FoodItem> _filtered = [];   // filtered search results
  bool _isSearching = false;       // whether search mode is active
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load(); ///loads all food items when screen loads
  }

  /// fetch all food items from the database
  Future<void> _load() async {
    _foods = await DBHelper.instance.getFoods();
    _filtered = List.from(_foods); // Start with full list
    setState(() {});
  }

  /// search filter logic
  void _runSearch(String query) {
    final q = query.toLowerCase();
    _filtered = _foods.where((f) => f.name.toLowerCase().contains(q)).toList();
    setState(() {});
  }

  /// clear search, restores full list
  void _clearSearch() {
    _searchCtrl.clear();
    _filtered = List.from(_foods);
    _isSearching = false;
    setState(() {});
  }

  ///delete a food item
  Future<void> _delete(FoodItem f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete food?'),
        content: Text('Delete "${f.name}"?'),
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
      await DBHelper.instance.deleteFood(f.id!);
      await _load();
    }
  }

  ///navigate to the food editor
  Future<void> _openEditor([FoodItem? f]) async {
    final res = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddFoodScreen(existing: f)));

    if (res == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
          controller: _searchCtrl,
          autofocus: true,
          decoration: const InputDecoration(
              hintText: 'Search foods...',
              border: InputBorder.none),
          onChanged: _runSearch,
        )
            : const Text('Manage Foods'),

        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _clearSearch,
            )
          else
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                _isSearching = true;
                setState(() {});
              },
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),

      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          itemCount: _filtered.length,
          itemBuilder: (c, i) {
            final f = _filtered[i];
            return Card(
              child: ListTile(
                title: Text(f.name),
                subtitle: Text('\$${f.price.toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openEditor(f)),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _delete(f)),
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
