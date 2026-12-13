import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';
import '../services/download_service.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({Key? key}) : super(key: key);

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> with SingleTickerProviderStateMixin {
  late AnimationController _spin;
  double _progress = 0.32;
  bool _liked = false;
  bool _showLyrics = false;
  int _currentLyric = 2;
  final ScrollController _lyricScroll = ScrollController();
  double _downloadProgress = -1; // -1 未下载, 0~1 下载中, 2 完成

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    _lyricScroll.dispose();
    super.dispose();
  }

  void _startDownload(Song song) async {
    if (song.audioUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('该歌曲音源未覆盖，无法下载')));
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('下载完成，可在「我的-下载管理」查看')));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _downloadProgress = -1);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('下载失败：$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ps = PlayerState.of(context);
    final song = ps.current;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [song.coverColor.withOpacity(0.55), AppColors.bg],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _topBar(context, song),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showLyrics = !_showLyrics),
                  child: _showLyrics ? _lyricsView(song) : _coverView(ps, song),
                ),
              ),
              _controls(ps, song),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.keyboard_arrow_down, size: 30, color: Colors.white), onPressed: () => Navigator.pop(context)),
          Expanded(
            child: Column(
              children: [
                Text(song.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(song.artist, style: const TextStyle(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.more_horiz, color: Colors.white), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _coverView(PlayerState ps, Song song) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: ps.playing ? _spin : AlwaysStoppedAnimation(_spin.value),
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: song.coverColor,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 12))],
              ),
              child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 105))),
            ),
          ),
          const SizedBox(height: 20),
          const Text('轻触切换歌词', style: TextStyle(fontSize: 11, color: Colors.white60)),
        ],
      ),
    );
  }

  /// Apple Music 风格歌词：当前行放大高亮、其余渐隐、自动滚动
  Widget _lyricsView(Song song) {
    final lyrics = song.lyrics.isNotEmpty ? song.lyrics : kDemoLyrics;
    return Column(
      children: [
        const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('歌词', style: TextStyle(fontSize: 12, color: Colors.white60))),
        Expanded(
          child: ListView.builder(
            controller: _lyricScroll,
            padding: const EdgeInsets.symmetric(vertical: 60),
            itemCount: lyrics.length,
            itemBuilder: (_, i) {
              final active = i == _currentLyric;
              return GestureDetector(
                onTap: () {
                  setState(() => _currentLyric = i);
                  _lyricScroll.animateTo(
                    i * 56.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
                  alignment: Alignment.center,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: TextStyle(
                      fontSize: active ? 24 : 17,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                      color: active ? Colors.white : Colors.white54,
                      height: 1.4,
                    ),
                    child: Text(lyrics[i], textAlign: TextAlign.center),
                  ),
                ),
              );
            },
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('轻触切换封面', style: TextStyle(fontSize: 11, color: Colors.white60))),
      ],
    );
  }

  Widget _controls(PlayerState ps, Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
            child: Slider(value: _progress, onChanged: (v) => setState(() => _progress = v)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('01:34', style: TextStyle(fontSize: 10, color: Colors.white70)),
                Text('04:29', style: TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(icon: const Icon(Icons.shuffle, color: Colors.white70, size: 22), onPressed: () {}),
              IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white, size: 34), onPressed: () {}),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                child: IconButton(
                  icon: Icon(ps.playing ? Icons.pause : Icons.play_arrow, color: AppColors.red, size: 32),
                  onPressed: ps.onTogglePlay,
                ),
              ),
              IconButton(icon: const Icon(Icons.skip_next, color: Colors.white, size: 34), onPressed: () {}),
              IconButton(icon: const Icon(Icons.repeat, color: Colors.white70, size: 22), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(icon: Icon(_liked ? Icons.favorite : Icons.favorite_border, color: _liked ? AppColors.red : Colors.white70, size: 22), onPressed: () => setState(() => _liked = !_liked)),
              _downloadButton(song),
              IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white70, size: 22), onPressed: () {}),
              IconButton(icon: const Icon(Icons.queue_music, color: Colors.white70, size: 22), onPressed: () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _downloadButton(Song song) {
    if (_downloadProgress >= 0 && _downloadProgress < 1) {
      return SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(value: _downloadProgress, color: Colors.white, strokeWidth: 2, backgroundColor: Colors.white30),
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
