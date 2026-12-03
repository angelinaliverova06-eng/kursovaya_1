import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class LiveWorkoutScreen extends StatefulWidget {
  const LiveWorkoutScreen({super.key});

  @override
  State<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends State<LiveWorkoutScreen> {
  VideoPlayerController? _videoController;
  WebSocketChannel? _channel;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _aiResult;
  Timer? _sendTimer;

  @override
  void initState() {
    super.initState();
    _initVideo();
    _connectWebSocket();
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/squat_video.mp4');
    try {
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.play();
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка видео: $e')));
      }
    }
  }

  void _connectWebSocket() {
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://127.0.0.1:8001/ai/ws/analyze'),
    );

    _channel!.stream.listen(
      (message) {
        final data = jsonDecode(message);
        setState(() {
          _aiResult = data;
          _isAnalyzing = false;
        });
      },
      onError: (error) {
        print('Ошибка WebSocket: $error');
      },
    );

    _sendTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_isAnalyzing && _channel != null) {
        _isAnalyzing = true;
        try {
          _channel!.sink.add(Uint8List(0));
        } catch (e) {
          _isAnalyzing = false;
        }
      }
    });
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _videoController?.dispose();
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('ИИ Трекер (Симуляция)')),
      body: _videoController == null || !_videoController!.value.isInitialized
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 30,
                  left: 20,
                  right: 20,
                  child: Card(
                    color: Colors.black.withOpacity(0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Анализ в реальном времени',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _aiResult != null
                                ? 'Повторений: ${_aiResult!["reps_counted"]}'
                                : 'Подключение...',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_aiResult != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              'Техника: ${(_aiResult!["form_score"] * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
