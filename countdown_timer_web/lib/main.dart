import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'dart:html' as html;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countdown Timer with Web Notifications',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CountdownTimerPage(),
    );
  }
}

class CountdownTimerPage extends StatefulWidget {
  @override
  _CountdownTimerPageState createState() => _CountdownTimerPageState();
}

class _CountdownTimerPageState extends State<CountdownTimerPage> {
  Timer? _timer;
  int _start = 0;
  String _timeString = "00:00";
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void showMessage(String msg) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Hinweis'),
          content: Text(msg),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void startCountdown(int duration) {
    setState(() {
      _start = duration;
      _timeString = formatDuration(duration);
    });

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_start > 0) {
        setState(() {
          _start--;
          _timeString = formatDuration(_start);
        });
      } else {
        _timer?.cancel();
        showNotification();
      }
    });
  }

  String formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secondsRemaining = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secondsRemaining";
  }

  void setCountdown() {
    int duration = int.tryParse(_controller.text) ?? 0;
    startCountdown(duration); // Use seconds directly
    _controller.clear();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      askNotificationPermission();
    });
  }

  Future<void> askNotificationPermission() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Benachrichtigungen aktivieren?'),
        content: Text(
          'Möchtest du eine Benachrichtigung erhalten, '
          'wenn dein Countdown beendet ist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Nein'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Ja'),
          ),
        ],
      ),
    );

    if (result == true && html.Notification.supported) {
      final permission = await html.Notification.requestPermission();

      showMessage('Permission: $permission');
    }
  }

  void requestNotificationPermission() {
    if (!html.Notification.supported) {
      showMessage('This browser does not support notifications.');
      return;
    }

    final permission = html.Notification.requestPermission();
    showMessage('Notification permission: $permission');
  }

  void showNotification() {
    if (!html.Notification.supported) {
      showMessage("nicht erlaubt");
      return;
    }
    if (html.Notification.permission == 'granted') {
      showMessage("show messeage");
      html.Notification(
        'Countdown Finished!',
        body: 'Your set countdown has ended.',
      );
    } else {
      showMessage('Notification permission not granted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Countdown Timer')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Set your countdown in seconds:',
              style: TextStyle(fontSize: 20),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Seconds', // Changed label to Seconds
                ),
              ),
            ),
            ElevatedButton(
              onPressed: setCountdown,
              child: Text('Start Countdown'),
            ),
            SizedBox(height: 20),
            Text('Time left: $_timeString', style: TextStyle(fontSize: 36)),
          ],
        ),
      ),
    );
  }
}
