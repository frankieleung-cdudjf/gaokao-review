import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../data.dart';
import 'music_source.dart';

/// 真实音频播放服务：播放时按歌曲所属音源动态获取真实播放地址再播放。
/// 不内置任何受版权保护的音频，仅调用用户配置音源返回的合法 URL。
class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  List<Song> _queue = const [];
  int _index = 0;
  LoopMode _loop = LoopMode.off;
  bool _ready = false;
  bool _loading = false;
  String _error = '';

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
  }

  bool get ready => _ready;
  bool get loading => _loading;
  String get error => _error;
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

  /// 播放队列中第 index 首：动态解析真实 URL。
  Future<void> _playAt(int index, {bool autoPlay = true}) async {
    if (_queue.isEmpty) return;
    _index = index.clamp(0, _queue.length - 1);
    final song = _queue[_index];
    _loading = true;
    _error = '';
    notifyListeners();

    String url = song.audioUrl; // 内置演示曲用自带 URL
    if (song.remoteId.isNotEmpty && song.sourceId.isNotEmpty) {
      try {
        final remote = RemoteSong(
          id: song.remoteId, title: song.title, artist: song.artist,
          album: song.album, sourceId: song.sourceId,
          platform: song.sourceId.startsWith('qq') ? 'qq' : 'netease',
        );
        url = await MusicSourceService.instance.getPlayUrl(remote);
      } catch (e) {
        _error = '获取播放地址失败：$e';
      }
    }

    _loading = false;
    if (url.isEmpty) {
      _error = _error.isEmpty ? '该音源未返回播放地址（可能需要会员或音源失效）' : _error;
      notifyListeners();
      return;
    }
    try {
      await _player.setUrl(url);
      _ready = true;
      if (autoPlay) await _player.play();
    } catch (e) {
      _error = '播放失败：$e';
      _ready = false;
    }
    notifyListeners();
  }

  Future<void> playSong(Song song) async {
    final i = _queue.indexWhere(
      (s) => s.title == song.title && s.artist == song.artist,
    );
    if (i >= 0 && i == _index && _ready) {
      if (!_player.playing) await _player.play();
      return;
    }
    if (i >= 0) {
      await _playAt(i);
    } else {
      _queue = [song] + _queue;
      await _playAt(0);
    }
  }

  Future<void> playQueue(List<Song> songs, int index) async {
    _queue = List.unmodifiable(songs.isEmpty ? SongLibrary.all : songs);
    await _playAt(index);
  }

  Future<void> togglePlay() async {
    if (!_ready) {
      if (_queue.isNotEmpty) await _playAt(_index);
      return;
    }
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
    var next = _index + 1;
    if (next >= _queue.length) {
      if (_loop == LoopMode.off) {
        await _player.pause();
        return;
      }
      next = 0;
    }
    await _playAt(next);
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (_player.position > const Duration(seconds: 3) || _index == 0) {
      await _player.seek(Duration.zero);
      return;
    }
    await _playAt(_index - 1);
  }

  Future<void> seek(Duration d) async {
    if (_ready) await _player.seek(d);
  }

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

  /// 当前歌曲的真实歌词（异步，来自音源）。
  Future<List<LyricLine>> currentLyrics() async {
    final song = current;
    if (song.remoteId.isEmpty || song.sourceId.isEmpty) {
      return song.lyrics.isNotEmpty ? song.lyrics : LyricMatcher.match(song);
    }
    final remote = RemoteSong(
      id: song.remoteId, title: song.title, artist: song.artist,
      album: song.album, sourceId: song.sourceId,
      platform: song.sourceId.startsWith('qq') ? 'qq' : 'netease',
    );
    final lyrics = await MusicSourceService.instance.getLyrics(remote);
    return lyrics.isNotEmpty ? lyrics : LyricMatcher.match(song);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
