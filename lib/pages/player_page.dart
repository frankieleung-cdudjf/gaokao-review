import 'package:flutter/material.dart';
import 'dart:async';
import '../main.dart';
import '../data.dart';
import '../services/download_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({Key? key}) : super(key: key);

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> with SingleTickerProviderStateMixin {
  late AnimationController _spin;
  bool _showLyrics = false;
  bool _liked = false;
  final ScrollController _lyricScroll = ScrollController();
  double _downloadProgress = -1;
  StreamSubscription<Duration>? _posSub;
  Duration _position = Duration.zero;
  Duration? _duration;

  final AudioService _audio = audioService; // 全局单例，跨路由可用

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _posSub = _audio.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _audio.durationStream.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _audio.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _spin.dispose();
    _lyricScroll.dispose();
    _posSub?.cancel();
    _audio.removeListener(_onChanged);
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  void _startDownload(Song song) async {
    if (song.audioUrl.isEmpty) {
      _toast('该歌曲音源未覆盖，无法下载');
      return;
    }
    setState(() => _downloadProgress = 0);
    try {
      await DownloadService.instance.download(
        url: song.audioUrl,
        fileName: '${song.title}-${song.artist}',
        onProgress: (p) {
          if (mounted) setState(() => _downloadProgress = p);
        },
      );
      if (mounted) {
        setState(() => _downloadProgress = 2);
        _toast('下载完成，可在「我的 - 下载管理」查看');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _downloadProgress = -1);
        _toast('下载失败：$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = _audio.current;
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              song.coverColor.withOpacity(0.9),
              song.coverColor.withOpacity(0.4),
              AppColors.bg,
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _topBar(context, song),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showLyrics = !_showLyrics),
                  child: _showLyrics ? _lyricsView(song) : _coverView(song),
                ),
              ),
              _controls(song),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 32, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                const Text('正在播放', style: TextStyle(fontSize: 11, color: Colors.white70)),
                const SizedBox(height: 2),
                Text(song.artist, style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () => _toast('${song.title} · ${song.album}'),
          ),
        ],
      ),
    );
  }

  Widget _coverView(Song song) {
    final total = _duration ?? const Duration(seconds: 300);
    if (_audio.isPlaying) {
      if (!_spin.isAnimating) _spin.repeat();
    } else if (_spin.isAnimating) {
      _spin.stop();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: _spin,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: song.coverColor,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 40, offset: const Offset(0, 16))],
              ),
              child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 120))),
            ),
          ),
          const SizedBox(height: 40),
          Text(song.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 8),
          Text(song.artist, style: const TextStyle(fontSize: 15, color: Colors.white70)),
          const SizedBox(height: 28),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: total.inMilliseconds > 0 ? _position.inMilliseconds / total.inMilliseconds : 0,
              backgroundColor: Colors.white30,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 8),
          const Text('轻触切换歌词', style: TextStyle(fontSize: 11, color: Colors.white60)),
        ],
      ),
    );
  }

  /// Apple Music 风格歌词：当前行放大高亮、其余渐隐、随进度自动滚动。
  Widget _lyricsView(Song song) {
    final lines = LyricMatcher.match(song);
    final active = LyricMatcher.activeIndex(lines, _position);

    if (_lyricScroll.hasClients) {
      final target = (active * 56.0 - 120).clamp(0.0, _lyricScroll.position.maxScrollExtent);
      if ((_position.inMilliseconds % 1000) < 150) {
        _lyricScroll.animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('歌词 · ${song.title}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
        ),
        Expanded(
          child: ListView.builder(
            controller: _lyricScroll,
            padding: const EdgeInsets.symmetric(vertical: 140),
            itemCount: lines.length,
            itemBuilder: (_, i) {
              final isActive = i == active;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 24),
                alignment: Alignment.center,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontSize: isActive ? 25 : 18,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                    color: isActive ? Colors.white : Colors.white38,
                    height: 1.35,
                  ),
                  child: Text(lines[i].text, textAlign: TextAlign.center),
                ),
              );
            },
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('轻触切换封面', style: TextStyle(fontSize: 11, color: Colors.white60))),
      ],
    );
  }

  Widget _controls(Song song) {
    final total = _duration ?? const Duration(seconds: 300);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white30,
              thumbColor: Colors.white,
              overlayColor: Colors.white24,
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: total.inMilliseconds > 0
                  ? (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
                  : 0,
              onChanged: (v) => _audio.seek(Duration(milliseconds: (v * total.inMilliseconds).toInt())),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(_position), style: const TextStyle(fontSize: 10, color: Colors.white70)),
                Text(_fmt(total), style: const TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(Icons.shuffle, color: _audio.shuffle ? AppColors.red : Colors.white70, size: 22),
                onPressed: () => _audio.toggleShuffle(),
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous, color: Colors.white, size: 36),
                onPressed: () => _audio.previous(),
              ),
              Container(
                width: 68, height: 68,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                child: IconButton(
                  icon: Icon(_audio.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 34),
                  onPressed: () => _audio.togglePlay(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, color: Colors.white, size: 36),
                onPressed: () => _audio.next(),
              ),
              IconButton(
                icon: Icon(
                  _audio.loop == LoopMode.off
                      ? Icons.repeat
                      : _audio.loop == LoopMode.one
                          ? Icons.repeat_one
                          : Icons.repeat_on,
                  color: _audio.loop == LoopMode.off ? Colors.white70 : AppColors.red,
                  size: 22,
                ),
                onPressed: () => _audio.cycleLoop(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(_liked ? Icons.favorite : Icons.favorite_border,
                  color: _liked ? AppColors.red : Colors.white70, size: 22),
                onPressed: () => setState(() => _liked = !_liked),
              ),
              _downloadButton(song),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white70, size: 22),
                onPressed: () => Share.share('${song.title} - ${song.artist}（来自旋律 App）'),
              ),
              IconButton(
                icon: const Icon(Icons.queue_music, color: Colors.white70, size: 22),
                onPressed: () => _toast('播放队列：${_audio.queue.length} 首'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _downloadButton(Song song) {
    if (_downloadProgress >= 0 && _downloadProgress < 1) {
      return SizedBox(
        width: 28, height: 28,
        child: CircularProgressIndicator(
          value: _downloadProgress, color: Colors.white, strokeWidth: 2,
          backgroundColor: Colors.white30,
        ),
      );
    }
    return IconButton(
      icon: Icon(
        _downloadProgress == 2 ? Icons.check_circle : Icons.download_outlined,
        color: _downloadProgress == 2 ? Colors.greenAccent : Colors.white70,
        size: 22,
      ),
      onPressed: () => _startDownload(song),
    );
  }
}
