import 'package:material_ui/material_ui.dart';

import 'chat_screen.dart';

import 'dart:math';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final TextEditingController usernameController = TextEditingController();

  void handleContinue() {
    String username = usernameController.text.trim();

    if (username.isEmpty) {
      username = 'user${Random().nextInt(1000)}';
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatScreen(username: username)),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Enter a Username',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type your username',
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: 220,
                child: ElevatedButton(
                  onPressed: handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Continue to Chat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
