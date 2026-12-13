import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../data.dart';

/// 一个音源 = 四类 HTTP 接口模板 + 响应解析方式。
/// 模板占位符：{keyword} 搜索词、{id} 歌曲ID、{playlistId} 歌单ID。
/// 通过 JSON 导入，实现"可导入音源架构"——不内置任何受版权保护的音频。
class MusicSource {
  final String id;
  final String name;
  final String colorHex;
  final String searchUrl;
  final String playlistUrl;
  final String songUrlUrl;
  final String lyricUrl;
  final String platform; // netease / qq
  bool enabled;

  MusicSource({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.searchUrl,
    required this.playlistUrl,
    required this.songUrlUrl,
    required this.lyricUrl,
    required this.platform,
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'colorHex': colorHex,
    'searchUrl': searchUrl, 'playlistUrl': playlistUrl,
    'songUrlUrl': songUrlUrl, 'lyricUrl': lyricUrl,
    'platform': platform, 'enabled': enabled,
  };

  factory MusicSource.fromJson(Map<String, dynamic> j) => MusicSource(
    id: j['id'] as String,
    name: j['name'] as String,
    colorHex: j['colorHex'] as String? ?? '#E8443F',
    searchUrl: j['searchUrl'] as String? ?? '',
    playlistUrl: j['playlistUrl'] as String? ?? '',
    songUrlUrl: j['songUrlUrl'] as String? ?? '',
    lyricUrl: j['lyricUrl'] as String? ?? '',
    platform: j['platform'] as String? ?? 'netease',
    enabled: j['enabled'] as bool? ?? true,
  );
}

/// 搜索结果（真实远端歌曲，带音源归属与平台ID，用于后续取播放地址）
class RemoteSong {
  final String id;        // 平台歌曲ID
  final String title;
  final String artist;
  final String album;
  final String sourceId;  // 来自哪个音源
  final String platform;

  const RemoteSong({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.sourceId,
    required this.platform,
  });

  Song toSong({required String audioUrl, List<LyricLine>? lyrics}) => Song(
    title: title,
    artist: artist,
    album: album,
    duration: '--:--',
    coverColor: const Color(0xFF6C7A89),
    emoji: '🎵',
    audioUrl: audioUrl,
    lyrics: lyrics ?? const [],
    remoteId: id,
    sourceId: sourceId,
  );
}

/// 音源管理服务：真实 HTTP 调用 + 结果解析。
class MusicSourceService {
  static final MusicSourceService instance = MusicSourceService._();
  MusicSourceService._();

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: 15000,
    receiveTimeout: 15000,
    headers: {'User-Agent': 'Mozilla/5.0'},
  ));

  /// 内置开箱即用的网易云真实音源（平台公开接口，返回公开元数据与播放地址）。
  static MusicSource get builtinNetease => MusicSource(
    id: 'netease_builtin',
    name: '网易云音乐（内置）',
    colorHex: '#E8443F',
    platform: 'netease',
    searchUrl: 'https://music.163.com/api/search/get?s={keyword}&type=1&offset=0&limit=30',
    playlistUrl: 'https://music.163.com/api/playlist/detail?id={playlistId}',
    songUrlUrl: 'https://music.163.com/api/song/enhance/player/url?id={id}&ids=[{id}]&br=320000&csrf=',
    lyricUrl: 'https://music.163.com/api/song/lyric?id={id}&lv=1',
  );

  final List<MusicSource> sources = [builtinNetease];

  String _fill(String tpl, Map<String, String> vars) {
    var s = tpl;
    vars.forEach((k, v) {
      s = s.replaceAll('{$k}', Uri.encodeComponent(v));
    });
    return s;
  }

  /// 真实搜索：遍历启用的音源，聚合去重。
  Future<List<RemoteSong>> search(String keyword) async {
    final results = <RemoteSong>[];
    for (final src in sources.where((s) => s.enabled && s.searchUrl.isNotEmpty)) {
      try {
        final url = _fill(src.searchUrl, {'keyword': keyword});
        final resp = await _dio.get(url, options: Options(headers: {'Referer': 'https://music.163.com'}));
        if (resp.statusCode == 200) {
          if (src.platform == 'netease') {
            final songs = (resp.data['result']?['songs'] as List?) ?? [];
            for (final s in songs) {
              final artists = (s['artists'] as List?) ?? [];
              results.add(RemoteSong(
                id: s['id'].toString(),
                title: s['name'] ?? '未知',
                artist: artists.isNotEmpty ? (artists[0]['name'] ?? '') : '',
                album: s['album']?['name'] ?? '',
                sourceId: src.id,
                platform: src.platform,
              ));
            }
          } else if (src.platform == 'qq') {
            // QQ音乐返回 JSONP：client_search_cp?format=json 直接是 JSON
            final songs = (resp.data['data']?['song']?['list'] as List?) ?? [];
            for (final s in songs) {
              final singers = (s['singer'] as List?) ?? [];
              results.add(RemoteSong(
                id: s['songmid']?.toString() ?? s['songid']?.toString() ?? '',
                title: s['songname'] ?? '未知',
                artist: singers.isNotEmpty ? (singers[0]['name'] ?? '') : '',
                album: s['albumname'] ?? '',
                sourceId: src.id,
                platform: src.platform,
              ));
            }
          }
        }
      } catch (_) {
        // 单个音源失败不影响其他音源
      }
    }
    // 按标题去重
    final seen = <String>{};
    return results.where((s) => seen.add(s.title + s.artist)).toList();
  }

  /// 真实解析歌单链接：从链接提取歌单ID，拉取真实曲目。
  Future<List<RemoteSong>> parsePlaylist(String link) async {
    final src = sources.firstWhere(
      (s) => s.enabled && s.platform == 'netease' && s.playlistUrl.isNotEmpty,
      orElse: () => sources.first,
    );
    final id = _extractPlaylistId(link);
    if (id.isEmpty) return [];
    final url = _fill(src.playlistUrl, {'playlistId': id});
    final resp = await _dio.get(url, options: Options(headers: {'Referer': 'https://music.163.com'}));
    final tracks = (resp.data['result']?['tracks'] as List?) ?? [];
    return tracks.map((t) {
      final artists = (t['artists'] as List?) ?? [];
      return RemoteSong(
        id: t['id'].toString(),
        title: t['name'] ?? '未知',
        artist: artists.isNotEmpty ? (artists[0]['name'] ?? '') : '',
        album: t['album']?['name'] ?? '',
        sourceId: src.id,
        platform: src.platform,
      );
    }).toList();
  }

  /// 从歌单链接提取ID（支持 /playlist?id=xxx 与 /playlist/xxx 形式）。
  String _extractPlaylistId(String link) {
    final reg = RegExp(r'(?:id=|/playlist/|playlist\?)(\d+)');
    final m = reg.firstMatch(link);
    return m?.group(1) ?? '';
  }

  /// 真实获取播放地址。
  Future<String> getPlayUrl(RemoteSong song) async {
    final src = sources.firstWhere(
      (s) => s.id == song.sourceId,
      orElse: () => sources.first,
    );
    if (src.songUrlUrl.isEmpty) return '';
    final url = _fill(src.songUrlUrl, {'id': song.id});
    final resp = await _dio.get(url, options: Options(headers: {'Referer': 'https://music.163.com'}));
    final data = (resp.data['data'] as List?) ?? [];
    if (data.isNotEmpty) return data[0]['url']?.toString() ?? '';
    return '';
  }

  /// 真实获取歌词并解析为时间轴。
  Future<List<LyricLine>> getLyrics(RemoteSong song) async {
    final src = sources.firstWhere(
      (s) => s.id == song.sourceId,
      orElse: () => sources.first,
    );
    if (src.lyricUrl.isEmpty) return const [];
    try {
      final url = _fill(src.lyricUrl, {'id': song.id});
      final resp = await _dio.get(url, options: Options(headers: {'Referer': 'https://music.163.com'}));
      final lrc = resp.data['lrc']?['lyric'] as String? ?? '';
      return parseLrc(lrc);
    } catch (_) {
      return const [];
    }
  }

  /// LRC 文本解析： [mm:ss.xx]歌词  ->  LyricLine
  List<LyricLine> parseLrc(String lrc) {
    final lines = <LyricLine>[];
    final lineRe = RegExp(r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\](.*)');
    for (final line in lrc.split('\n')) {
      final m = lineRe.firstMatch(line);
      if (m == null) continue;
      final min = int.tryParse(m.group(1) ?? '0') ?? 0;
      final sec = int.tryParse(m.group(2) ?? '0') ?? 0;
      final frac = m.group(3) ?? '0';
      final ms = frac.padRight(3, '0').substring(0, 3);
      final millis = int.tryParse(ms) ?? 0;
      final text = m.group(4)?.trim() ?? '';
      if (text.isEmpty) continue;
      lines.add(LyricLine(Duration(minutes: min, seconds: sec, milliseconds: millis), text));
    }
    lines.sort((a, b) => a.time.compareTo(b.time));
    return lines;
  }

  /// 导入音源配置（JSON 数组或单个对象）。
  int importSources(String jsonText) {
    final decoded = jsonDecode(jsonText);
    final list = decoded is List ? decoded : [decoded];
    var count = 0;
    for (final item in list) {
      try {
        final src = MusicSource.fromJson(Map<String, dynamic>.from(item));
        if (src.name.isNotEmpty) {
          sources.removeWhere((s) => s.id == src.id);
          sources.add(src);
          count++;
        }
      } catch (_) {}
    }
    return count;
  }

  String exportSourcesJson() {
    return jsonEncode(sources.map((s) => s.toJson()).toList());
  }
}
