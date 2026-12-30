import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'item.dart';

class DatabaseHelper {
  static const String boxName = 'itemsBox';

  // Initialize Database
  Future<void> initDatabase() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ItemAdapter());
    }

    await Hive.openBox<Item>(boxName);
  }

  // CREATE
  Future<void> insertItem(String name) async {
    final box = Hive.box<Item>(boxName);

    await box.add(Item(name));
  }

  // READ
  List<Item> getItems() {
    final box = Hive.box<Item>(boxName);

    return box.values.toList();
  }

  // UPDATE
  Future<void> updateItem(int index, String name) async {
    final box = Hive.box<Item>(boxName);

    await box.putAt(index, Item(name));
  }

  // DELETE
  Future<void> deleteItem(int index) async {
    final box = Hive.box<Item>(boxName);

    await box.deleteAt(index);
  }
}
