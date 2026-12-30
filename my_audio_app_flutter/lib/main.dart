import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(AudioPlaybackApp());
}

class AudioPlaybackApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Playback App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: AudioPlaybackScreen(),
    );
  }
}

class AudioPlaybackScreen extends StatefulWidget {
  @override
  _AudioPlaybackScreenState createState() => _AudioPlaybackScreenState();
}

class _AudioPlaybackScreenState extends State<AudioPlaybackScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  Future<void> _playAudio() async {
    try {
      await _audioPlayer.play(AssetSource('player.mp3'));

      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();

    setState(() {
      _isPlaying = false;
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Audio Playback')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Press a button to control audio playback:',
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _isPlaying ? null : _playAudio,
                  child: Text('Play'),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: !_isPlaying ? null : _stopAudio,
                  child: Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
