import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
// ඔබගේ audio_service ගොනුව මෙලෙස ආනයනය කරන්න
import '../services/audio_service.dart';

class SuttaReaderScreen extends StatefulWidget {
  final String suttaTitle;
  final String suttaContent;
  final String audioUrl; // ඔබගේ ශ්‍රව්‍ය පථයේ URL එක

  const SuttaReaderScreen({
    Key? key,
    required this.suttaTitle,
    required this.suttaContent,
    required this.audioUrl,
  }) : super(key: key);

  @override
  State<SuttaReaderScreen> createState() => _SuttaReaderScreenState();
}

class _SuttaReaderScreenState extends State<SuttaReaderScreen> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initAudio();
  }

  void _initAudio() async {
    try {
      await _audioPlayer.setUrl(widget.audioUrl);
      
      _audioPlayer.playerStateStream.listen((state) {
        setState(() {
          _isPlaying = state.playing;
        });
      });

      _audioPlayer.durationStream.listen((newDuration) {
        setState(() {
          _duration = newDuration ?? Duration.zero;
        });
      });

      _audioPlayer.positionStream.listen((newPosition) {
        setState(() {
          _position = newPosition;
        });
      });
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return [if (duration.inHours > 0) hours, minutes, seconds].join(':');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.suttaTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          widget.suttaContent,
          style: const TextStyle(fontSize: 16.0, height: 1.5),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    iconSize: 48,
                    onPressed: _togglePlayPause,
                  ),
                ],
              ),
              Slider(
                min: 0,
                max: _duration.inSeconds.toDouble(),
                value: _position.inSeconds.clamp(0, _duration.inSeconds).toDouble(),
                onChanged: (value) async {
                  final position = Duration(seconds: value.toInt());
                  await _audioPlayer.seek(position);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(_position)),
                    Text(_formatDuration(_duration)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
