import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'dart:convert';

String url = "http://192.168.43.182:3000";

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'To-Do List', home: TodoList());
  }
}

class TodoList extends StatefulWidget {
  @override
  _TodoListState createState() => _TodoListState();
}

class _TodoListState extends State<TodoList> {
  List todos = [];
  String newTodo = '';

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  // Fetch the todos from the API
  Future<void> fetchTodos() async {
    final response = await http.get(
      Uri.parse('$url/todos'),
    ); // Replace with your API URL
    if (response.statusCode == 200) {
      setState(() {
        todos = json.decode(response.body);
      });
    } else {
      throw Exception('Failed to load todos');
    }
  }

  // Add a new todo to the API
  Future<void> addTodo() async {
    if (newTodo.isEmpty) return;

    final response = await http.post(
      Uri.parse('$url/todos'), // Replace with your API URL
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{'title': newTodo}),
    );

    if (response.statusCode == 201) {
      fetchTodos();
      setState(() {
        newTodo = '';
      });
    } else {
      throw Exception('Failed to add todo');
    }
  }

  // Delete a todo from the API
  Future<void> deleteTodo(int id) async {
    final response = await http.delete(
      Uri.parse('$url:3000/todos/$id'),
    ); // Replace with your API URL

    if (response.statusCode == 200) {
      fetchTodos();
    } else {
      throw Exception('Failed to delete todo');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('To-Do List')),
      body: Column(
        children: [
          TextField(
            onChanged: (value) {
              setState(() {
                newTodo = value;
              });
            },
            decoration: InputDecoration(labelText: 'New To-Do'),
          ),
          ElevatedButton(onPressed: addTodo, child: Text('Add To-Do')),
          Expanded(
            child: ListView.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(todos[index]['title']),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => deleteTodo(todos[index]['id']),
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
