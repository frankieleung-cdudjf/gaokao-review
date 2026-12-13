import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../data.dart';

/// 真实音频播放服务：基于 just_audio，管理播放/暂停/进度/上一首下一首/循环/随机。
/// 音源为音源返回的合法 URL（默认指向公开测试音频），不破解任何版权保护。
class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  List<Song> _queue = const [];
  int _index = 0;
  LoopMode _loop = LoopMode.off;
  bool _ready = false;

  AudioService() {
    _player.playerStateStream.listen((state) {
      notifyListeners();
      if (state.processingState == ProcessingState.completed && _queue.isNotEmpty) {
        next(auto: true);
      }
    });
    _player.currentIndexStream.listen((i) {
      if (i != null && i != _index) {
        _index = i;
        notifyListeners();
      }
    });
    _initQueue(SongLibrary.all, 0, autoPlay: false);
  }

  bool get ready => _ready;
  bool get isPlaying => _player.playing;
  Song get current => _queue.isNotEmpty ? _queue[_index] : SongLibrary.all.first;
  int get currentIndex => _index;
  List<Song> get queue => _queue;
  LoopMode get loop => _loop;
  bool get shuffle => _player.shuffleModeEnabled;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Duration get position => _player.position;
  Duration? get duration => _player.duration;

  Future<void> _initQueue(List<Song> songs, int index, {bool autoPlay = true}) async {
    _queue = List.unmodifiable(songs.isEmpty ? SongLibrary.all : songs);
    _index = index.clamp(0, _queue.length - 1);
    final sources = _queue.map((s) {
      final url = s.audioUrl.isNotEmpty ? s.audioUrl : '${kAudioBase}1.mp3';
      return AudioSource.uri(Uri.parse(url));
    }).toList();
    try {
      await _player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: _index,
      );
      _ready = true;
    } catch (e) {
      _ready = false;
      debugPrint('设置音源失败: $e');
    }
    notifyListeners();
    if (autoPlay) await _player.play();
  }

  /// 播放指定歌曲：已在队列中则定位，否则插到队首播放。
  Future<void> playSong(Song song) async {
    if (_player.shuffleModeEnabled) await _player.setShuffleModeEnabled(false);
    final i = _queue.indexWhere(
      (s) => s.title == song.title && s.artist == song.artist,
    );
    if (i >= 0) {
      if (i == _index) {
        if (!_player.playing) await _player.play();
        return;
      }
      await _player.seek(Duration.zero, index: i);
      await _player.play();
    } else {
      await _initQueue([song] + _queue, 0);
    }
  }

  /// 整队列播放（歌单/榜单/搜索结果用）。
  Future<void> playQueue(List<Song> songs, int index) => _initQueue(songs, index);

  Future<void> togglePlay() async {
    if (!_ready) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> next({bool auto = false}) async {
    if (_queue.isEmpty) return;
    if (auto && _loop == LoopMode.one) {
      await _player.seek(Duration.zero);
      await _player.play();
      return;
    }
    await _player.seekToNext();
    await _player.play();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (_player.position > const Duration(seconds: 3)) {
      await _player.seek(Duration.zero);
      return;
    }
    await _player.seekToPrevious();
  }

  Future<void> seek(Duration d) async => _player.seek(d);

  void toggleShuffle() {
    _player.setShuffleModeEnabled(!_player.shuffleModeEnabled);
    notifyListeners();
  }

  void cycleLoop() {
    _loop = _loop == LoopMode.off
        ? LoopMode.all
        : _loop == LoopMode.all
            ? LoopMode.one
            : LoopMode.off;
    _player.setLoopMode(_loop);
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
