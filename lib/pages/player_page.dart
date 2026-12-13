import 'package:flutter/material.dart';
import 'dart:async';
import '../main.dart';
import '../data.dart';
import '../services/audio_service.dart';
import '../services/download_service.dart';
import '../services/music_source.dart';
import '../widgets/apple_motion.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({Key? key}) : super(key: key);

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  bool _showLyrics = false;
  bool _liked = false;
  final ScrollController _lyricScroll = ScrollController();
  double _downloadProgress = -1;
  StreamSubscription<Duration>? _posSub;
  Duration _position = Duration.zero;
  Duration? _duration;
  List<LyricLine> _lyrics = const [];
  double _volume = 0.7;

  final AudioService _audio = audioService;

  @override
  void initState() {
    super.initState();
    _posSub = _audio.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _audio.durationStream.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _audio.addListener(_onChanged);
    _loadLyrics();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadLyrics() async {
    final l = await _audio.currentLyrics();
    if (mounted) setState(() => _lyrics = l);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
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
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  void _startDownload(Song song) async {
    if (song.audioUrl.isEmpty && song.remoteId.isEmpty) {
      _toast('该歌曲无可下载音源');
      return;
    }
    setState(() => _downloadProgress = 0);
    try {
      final url = song.audioUrl.isNotEmpty
          ? song.audioUrl
          : await MusicSourceService.instance.getPlayUrl(RemoteSong(
              id: song.remoteId, title: song.title, artist: song.artist,
              album: song.album, sourceId: song.sourceId,
              platform: song.sourceId.startsWith('qq') ? 'qq' : 'netease'));
      await DownloadService.instance.download(
        url: url,
        fileName: '${song.title}-${song.artist}',
        onProgress: (p) { if (mounted) setState(() => _downloadProgress = p); },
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
        duration: const Duration(milliseconds: 500),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE39A86), Color(0xFFD98AAE), Color(0xFFC68BC8), Color(0xFFEBB7A6)],
            stops: [0, 0.35, 0.7, 1],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部拖拽条
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                width: 44, height: 5,
                decoration: BoxDecoration(color: Colors.white60, borderRadius: BorderRadius.circular(3)),
              ),
              // 收起按钮
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showLyrics = !_showLyrics),
                  child: _showLyrics ? _lyricsView(song) : _coverView(song),
                ),
              ),
              _metaAndControls(song),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _coverView(Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Center(
        child: Hero(
          tag: 'player_cover',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              height: 340,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [song.coverColor.withOpacity(0.95), song.coverColor.withOpacity(0.6)],
                ),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 30, offset: const Offset(0, 12))],
              ),
              child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 120))),
            ),
          ),
        ),
      ),
    );
  }

  Widget _lyricsView(Song song) {
    final lines = _lyrics.isNotEmpty ? _lyrics : song.lyrics;
    final active = LyricMatcher.activeIndex(lines, _position);
    if (_lyricScroll.hasClients) {
      final target = (active * 56.0 - 120).clamp(0.0, _lyricScroll.position.maxScrollExtent);
      if ((_position.inMilliseconds % 1000) < 150) {
        _lyricScroll.animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      }
    }
    if (lines.isEmpty) {
      return const Center(child: Text('暂无歌词', style: TextStyle(color: Colors.white70, fontSize: 14)));
    }
    return ListView.builder(
      controller: _lyricScroll,
      padding: const EdgeInsets.symmetric(vertical: 120),
      itemCount: lines.length,
      itemBuilder: (_, i) {
        final isActive = i == active;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 24),
          alignment: Alignment.center,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: TextStyle(
              fontSize: isActive ? 24 : 17,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
              color: isActive ? Colors.white : Colors.white54,
              height: 1.35,
            ),
            child: Text(lines[i].text, textAlign: TextAlign.center),
          ),
        );
      },
    );
  }

  Widget _metaAndControls(Song song) {
    final total = _duration ?? const Duration(seconds: 300);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 歌名 + 歌手 + 收藏
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(song.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(song.artist, style: const TextStyle(fontSize: 13, color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
            ])),
            PressScale(
              onTap: () => setState(() => _liked = !_liked),
              child: Padding(padding: const EdgeInsets.all(8), child: Icon(_liked ? Icons.star : Icons.star_border, color: Colors.white, size: 26)),
            ),
            IconButton(icon: const Icon(Icons.more_horiz, color: Colors.white), onPressed: () => _toast('${song.title} · ${song.album}')),
          ]),
          const SizedBox(height: 16),
          // 进度条
          if (_audio.loading)
            const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
          else if (_audio.error.isNotEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_audio.error, style: const TextStyle(fontSize: 11, color: Colors.white), maxLines: 2))
          else ...[
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white.withOpacity(0.4),
                thumbColor: Colors.white,
                overlayColor: Colors.white24,
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: total.inMilliseconds > 0 ? (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0) : 0,
                onChanged: (v) => _audio.seek(Duration(milliseconds: (v * total.inMilliseconds).toInt())),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_fmt(_position), style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8))),
                // 母带标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                  child: const Text('♪ 母带', style: TextStyle(fontSize: 9, color: Colors.white)),
                ),
                Text('-${_fmt(total - _position)}', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8))),
              ]),
            ),
          ],
          const SizedBox(height: 12),
          // 控制按钮
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: Icon(Icons.shuffle, color: _audio.shuffle ? Colors.white : Colors.white70, size: 22), onPressed: () => _audio.toggleShuffle()),
            IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white, size: 36), onPressed: () => _audio.previous()),
            Container(width: 66, height: 66,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
              child: IconButton(icon: Icon(_audio.isPlaying ? Icons.pause : Icons.play_arrow, color: Color(0xFFD98AAE), size: 32), onPressed: () => _audio.togglePlay())),
            IconButton(icon: const Icon(Icons.skip_next, color: Colors.white, size: 36), onPressed: () => _audio.next()),
            IconButton(icon: Icon(_audio.loop == LoopMode.off ? Icons.repeat : _audio.loop == LoopMode.one ? Icons.repeat_one : Icons.repeat_on, color: _audio.loop == LoopMode.off ? Colors.white70 : Colors.white, size: 22), onPressed: () => _audio.cycleLoop()),
          ]),
          const SizedBox(height: 12),
          // 音量条
          Row(children: [
            Icon(Icons.volume_down, color: Colors.white.withOpacity(0.8), size: 18),
            Expanded(child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white, inactiveTrackColor: Colors.white.withOpacity(0.4),
                thumbColor: Colors.white, overlayColor: Colors.white24, trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              ),
              child: Slider(value: _volume, onChanged: (v) => setState(() => _volume = v)),
            )),
            Icon(Icons.volume_up, color: Colors.white.withOpacity(0.8), size: 18),
          ]),
          const SizedBox(height: 8),
          // 底部功能栏
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _bottomAction(Icons.phonelink, 'iPhone', () => _toast('输出设备：iPhone')),
            _bottomAction(Icons.comment_outlined, '', () => _toast('评论功能需登录')),
            _downloadButton(song),
            _bottomAction(Icons.chat_bubble_outline, '', () => Share.share('${song.title} - ${song.artist}')),
          ]),
        ],
      ),
    );
  }

  Widget _bottomAction(IconData icon, String label, VoidCallback onTap) {
    return PressScale(onTap: onTap, child: Column(children: [
      Icon(icon, color: Colors.white.withOpacity(0.85), size: 20),
      if (label.isNotEmpty) const SizedBox(height: 2),
      if (label.isNotEmpty) Text(label, style: TextStyle(fontSize: 9, color: Colors.white.withOpacity(0.8))),
    ]));
  }

  Widget _downloadButton(Song song) {
    if (_downloadProgress >= 0 && _downloadProgress < 1) {
      return SizedBox(width: 22, height: 22, child: CircularProgressIndicator(value: _downloadProgress, color: Colors.white, strokeWidth: 2, backgroundColor: Colors.white30));
    }
    return PressScale(
      onTap: () => _startDownload(song),
      child: Icon(_downloadProgress == 2 ? Icons.check_circle : Icons.download_outlined,
        color: _downloadProgress == 2 ? Colors.lightGreenAccent : Colors.white.withOpacity(0.85), size: 22),
    );
  }
}
