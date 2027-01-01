import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'ads.dart';
import 'media.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.media, required this.title});
  final Media media;
  final String title;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final VideoPlayerController _video;
  late final List<int> _pending = [...widget.media.midRolls];
  bool _inAd = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _video =
        VideoPlayerController.networkUrl(Uri.parse(widget.media.streamUrl));
    _start();
  }

  Future<void> _start() async {
    try {
      await _video.initialize();
      if (!mounted) return;
      _video.addListener(_onTick);
      await _video.play();
      setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = 'Video nahi chal paya');
    }
  }

  void _onTick() {
    final seconds = _video.value.position.inSeconds;
    if (_inAd || !_pending.any((s) => s <= seconds)) return;
    _pending.removeWhere((s) => s <= seconds);
    _inAd = true;
    unawaited(_midRoll());
  }

  Future<void> _midRoll() async {
    await _video.pause();
    if (!mounted) return;
    Ads.showBreak(onDone: () {
      _inAd = false;
      if (mounted) _video.play();
    });
  }

  @override
  void dispose() {
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: _error != null
            ? Text(_error!)
            : !_video.value.isInitialized
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: AspectRatio(
                          aspectRatio: _video.value.aspectRatio,
                          child: VideoPlayer(_video),
                        ),
                      ),
                      VideoProgressIndicator(_video, allowScrubbing: true),
                      ValueListenableBuilder(
                        valueListenable: _video,
                        builder: (_, value, __) => IconButton(
                          iconSize: 48,
                          icon: Icon(
                              value.isPlaying ? Icons.pause : Icons.play_arrow),
                          onPressed: () => value.isPlaying
                              ? _video.pause()
                              : _video.play(),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
