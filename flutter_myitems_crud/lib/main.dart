import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  await dbHelper.initDatabase();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Hive CRUD',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const ItemListScreen(),
    );
  }
}

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  final TextEditingController _controller = TextEditingController();

  List<Item> _items = [];

  // READ
  void _fetchItems() {
    setState(() {
      _items = _databaseHelper.getItems();
    });
  }

  // CREATE
  Future<void> _addItem() async {
    final name = _controller.text.trim();

    if (name.isEmpty) return;

    await _databaseHelper.insertItem(name);

    _controller.clear();

    _fetchItems();
  }

  // UPDATE
  Future<void> _updateItem(int index) async {
    final updateController = TextEditingController(text: _items[index].name);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Item'),
          content: TextField(
            controller: updateController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'New Item Name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, updateController.text.trim());
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    updateController.dispose();

    if (result != null && result.isNotEmpty) {
      await _databaseHelper.updateItem(index, result);
      _fetchItems();
    }
  }

  // DELETE
  Future<void> _deleteItem(int index) async {
    await _databaseHelper.deleteItem(index);

    _fetchItems();
  }

  @override
  void initState() {
    super.initState();

    _fetchItems();
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hive CRUD App'), centerTitle: true),

      body: Column(
        children: [
          // INPUT FIELD
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                hintText: 'Enter item name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
              onSubmitted: (_) => _addItem(),
            ),
          ),

          // ADD BUTTON
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ITEM COUNT
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'My Items',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text('Total: ${_items.length}'),
              ],
            ),
          ),

          // READ / DISPLAY ITEMS
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),

                          title: Text(item.name),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // EDIT BUTTON
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () {
                                  _updateItem(index);
                                },
                              ),

                              // DELETE BUTTON
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  _deleteItem(index);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
