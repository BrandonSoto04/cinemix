import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class VideosFromYoutube extends StatelessWidget {
  final List<VideoEntity> videos;

  const VideosFromYoutube({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox();

    final mainVideo = videos.first;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tráiler Oficial',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          _YoutubeWebViewPlayer(
            youtubeId: mainVideo.youtubeKey,
            name: mainVideo.name,
          ),
        ],
      ),
    );
  }
}

class _YoutubeWebViewPlayer extends StatefulWidget {
  final String youtubeId;
  final String name;

  const _YoutubeWebViewPlayer({
    required this.youtubeId,
    required this.name,
  });

  @override
  State<_YoutubeWebViewPlayer> createState() => _YoutubeWebViewPlayerState();
}

class _YoutubeWebViewPlayerState extends State<_YoutubeWebViewPlayer>
    with WidgetsBindingObserver {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..loadRequest(
        Uri.parse(
          'https://www.youtube-nocookie.com/embed/${widget.youtubeId}?playsinline=1&rel=0&enablejsapi=1',
        ),
        headers: {
          'Referer': 'https://cinemix.app/',
        },
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.of(context)) {
      _pauseVideo();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pauseVideo();
    }
  }

  Future<void> _pauseVideo() async {
    try {
      await _controller.runJavaScript('''
        (function() {
          var video = document.querySelector('video');
          if (video && !video.paused) {
            video.pause();
          }
          window.postMessage('{"event":"command","func":"pauseVideo","args":""}', '*');
        })();
      ''');
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pauseVideo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: WebViewWidget(controller: _controller),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}