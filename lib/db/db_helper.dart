import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/food_item.dart';
import '../models/plan.dart';

/// singleton class for handling database operations
class DBHelper {
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _db;

  ///databse getter, initialized if null
  Future<Database> get database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  ///initializes the database, creates tables and prepopulates
  Future<void> init() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'food_planner.db');
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    await _ensurePrepopulated();
  }

  /// creates tables for foods, plans, and plan_items
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE foods(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE plans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        target REAL NOT NULL,
        total REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE plan_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY(plan_id) REFERENCES plans(id) ON DELETE CASCADE
      )
    ''');
  }

  /// prepopulates the foods table with 20 default food items
  Future<void> _ensurePrepopulated() async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM foods')) ?? 0;
    if (count == 0) {
      final initial = [
        FoodItem(name: 'Chicken Sandwich', price: 6.99),
        FoodItem(name: 'Veggie Wrap', price: 5.49),
        FoodItem(name: 'Caesar Salad', price: 7.25),
        FoodItem(name: 'Margherita Pizza', price: 8.99),
        FoodItem(name: 'Cheeseburger', price: 7.75),
        FoodItem(name: 'Fish & Chips', price: 9.50),
        FoodItem(name: 'Pancake Stack', price: 6.50),
        FoodItem(name: 'Greek Yogurt', price: 3.99),
        FoodItem(name: 'Avocado Toast', price: 5.99),
        FoodItem(name: 'Quiche Slice', price: 4.99),
        FoodItem(name: 'Club Sandwich', price: 7.49),
        FoodItem(name: 'Tomato Soup', price: 3.75),
        FoodItem(name: 'Beef Tacos', price: 6.25),
        FoodItem(name: 'Sushi Roll', price: 8.50),
        FoodItem(name: 'Spaghetti Bolognese', price: 9.00),
        FoodItem(name: 'Fruit Bowl', price: 4.50),
        FoodItem(name: 'Chocolate Cake', price: 3.99),
        FoodItem(name: 'Iced Latte', price: 2.99),
        FoodItem(name: 'Smoothie', price: 4.25),
        FoodItem(name: 'Bagel & Cream Cheese', price: 2.75),
      ];

      final batch = db.batch();
      for (var f in initial) {
        batch.insert('foods', {'name': f.name, 'price': f.price});
      }
      await batch.commit(noResult: true);
    }
  }

  // ----- Foods CRUD -----

  /// returns all food items from the database
  Future<List<FoodItem>> getFoods() async {
    final db = await database;
    final rows = await db.query('foods', orderBy: 'name');
    return rows.map((r) => FoodItem.fromMap(r)).toList();
  }

  ///inserts a new food item into the database
  Future<int> insertFood(FoodItem f) async {
    final db = await database;
    return await db.insert('foods', {'name': f.name, 'price': f.price});
  }

  /// updates an existing food item
  Future<int> updateFood(FoodItem f) async {
    final db = await database;
    return await db.update('foods', {'name': f.name, 'price': f.price}, where: 'id = ?', whereArgs: [f.id]);
  }

  ///  deletes a food item by ID
  Future<int> deleteFood(int id) async {
    final db = await database;
    return await db.delete('foods', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Plans CRUD ----------------

  /// inserts a new plan with food quantities
  Future<int> insertPlan(Plan p, Map<int,int> quantities) async {
    final db = await database;
    return await db.transaction<int>((txn) async {
      final planId = await txn.insert('plans', {'name': p.name, 'date': p.date, 'target': p.target, 'total': p.total});
      for (var e in quantities.entries) {
        await txn.insert('plan_items', {'plan_id': planId, 'food_id': e.key, 'quantity': e.value});
      }
      return planId;
    });
  }

  ///gets a plan along with its food items
  Future<List<Plan>> getAllPlans() async {
    final db = await database;
    final rows = await db.query('plans', orderBy: 'date DESC');
    return rows.map((r) => Plan.fromMap(r)).toList();
  }

  /// Returns map { 'plan': Plan, 'items': List<Map> } where each item map includes:
  /// { id, plan_id, food_id, quantity, food_name, price }
  Future<Map<String, dynamic>?> getPlanWithItems(int planId) async {
    final db = await database;
    final pRows = await db.query('plans', where: 'id = ?', whereArgs: [planId]);
    if (pRows.isEmpty) return null;
    final plan = Plan.fromMap(pRows.first);
    final itemsRows = await db.rawQuery('''
      SELECT pi.id as id, pi.plan_id, pi.food_id, pi.quantity, f.name as food_name, f.price as price
      FROM plan_items pi
      JOIN foods f ON f.id = pi.food_id
      WHERE pi.plan_id = ?
    ''', [planId]);
    return {'plan': plan, 'items': itemsRows};
  }

  /// Updates a plan and its food items
  Future<int> updatePlan(int planId, Plan p, Map<int,int> quantities) async {
    final db = await database;
    return await db.transaction<int>((txn) async {
      await txn.update('plans', {'name': p.name, 'date': p.date, 'target': p.target, 'total': p.total}, where: 'id = ?', whereArgs: [planId]);
      await txn.delete('plan_items', where: 'plan_id = ?', whereArgs: [planId]);
      for (var e in quantities.entries) {
        await txn.insert('plan_items', {'plan_id': planId, 'food_id': e.key, 'quantity': e.value});
      }
      return planId;
    });
  }

  /// Deletes a plan and its associated items
  Future<int> deletePlan(int planId) async {
    final db = await database;
    return await db.transaction<int>((txn) async {
      await txn.delete('plan_items', where: 'plan_id = ?', whereArgs: [planId]);
      return await txn.delete('plans', where: 'id = ?', whereArgs: [planId]);
    });
  }
}
