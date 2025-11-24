import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/food_item.dart';

///screen to add or edit a food item
class AddFoodScreen extends StatefulWidget {
  final FoodItem? existing; ///pass existing item to edit
  const AddFoodScreen({super.key, this.existing});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      ///pre fill values if editing
      nameCtrl.text = widget.existing!.name;
      priceCtrl.text = widget.existing!.price.toString();
    }
  }

  ///saves food item
  Future<void> _save() async {
    final name = nameCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
    if (name.isEmpty || price <= 0) return;

    if (widget.existing == null) {
      await DBHelper.instance.insertFood(FoodItem(name: name, price: price));
    } else {
      await DBHelper.instance.updateFood(FoodItem(id: widget.existing!.id, name: name, price: price));
    }
    Navigator.pop(context, true);
  }

  /// ui elements
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Food' : 'Edit Food'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Save'))
          ],
        ),
      ),
    );
  }
}
