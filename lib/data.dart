import 'package:flutter/material.dart';

/// 带时间戳的歌词行——播放进度驱动高亮，实现歌词随音乐逐行滚动。
class LyricLine {
  final Duration time;
  final String text;
  const LyricLine(this.time, this.text);
}

/// 原创示例歌词（非任何版权歌曲歌词），用于演示时间轴联动。
const List<LyricLine> kLyricsA = [
  LyricLine(Duration(seconds: 0), '♪ 前奏 ♪'),
  LyricLine(Duration(seconds: 5), '这一路走来 光影交错'),
  LyricLine(Duration(seconds: 11), '风穿过街角 吹散了寂寞'),
  LyricLine(Duration(seconds: 17), '那些年少的梦 还鲜明如昨'),
  LyricLine(Duration(seconds: 23), '在心底轻轻 唱着这首歌'),
  LyricLine(Duration(seconds: 30), '♪ 间奏 ♪'),
  LyricLine(Duration(seconds: 37), '时间不停留 岁月如梭'),
  LyricLine(Duration(seconds: 44), '幸好有旋律 陪伴着我'),
  LyricLine(Duration(seconds: 51), '无论明天 去向何方'),
  LyricLine(Duration(seconds: 58), '这首歌 会记得 你我'),
  LyricLine(Duration(seconds: 66), '♪ 尾声 ♪'),
];

const List<LyricLine> kLyricsB = [
  LyricLine(Duration(seconds: 0), '♪ 音乐响起 ♪'),
  LyricLine(Duration(seconds: 6), '城市的灯光 一盏盏亮起'),
  LyricLine(Duration(seconds: 13), '我们沿着街 慢慢走下去'),
  LyricLine(Duration(seconds: 20), '说了太多的话 都藏进沉默'),
  LyricLine(Duration(seconds: 27), '只有这旋律 还 repetition'),
  LyricLine(Duration(seconds: 35), '♪ 间奏 ♪'),
  LyricLine(Duration(seconds: 43), '如果时间 能够倒流'),
  LyricLine(Duration(seconds: 51), '我还是会 牵你的手'),
  LyricLine(Duration(seconds: 59), '在每一个 路口'),
  LyricLine(Duration(seconds: 68), '♪ 尾声 ♪'),
];

const List<LyricLine> kLyricsC = [
  LyricLine(Duration(seconds: 0), '♪ 纯音乐 ♪'),
  LyricLine(Duration(seconds: 8), '让节奏带我 离开拥挤人群'),
  LyricLine(Duration(seconds: 16), '找一个角落 放空自己'),
  LyricLine(Duration(seconds: 24), '所有的烦恼 都交给旋律'),
  LyricLine(Duration(seconds: 33), '此刻只属于 我和这声音'),
  LyricLine(Duration(seconds: 42), '♪ 间奏 ♪'),
  LyricLine(Duration(seconds: 52), '不问来路 不问归期'),
  LyricLine(Duration(seconds: 62), '就让这歌 陪我到底'),
  LyricLine(Duration(seconds: 72), '♪ 尾声 ♪'),
];

/// 公开测试音频（创作共用，可合法播放/下载），让播放链路真实可用。
/// 接入你的合法音源后，替换 audioUrl 即可。
const String kAudioBase = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-';

class Song {
  final String title;
  final String artist;
  final String album;
  final String duration;
  final Color coverColor;
  final String emoji;
  final String audioUrl;
  final List<LyricLine> lyrics;
  final String remoteId;  // 平台歌曲ID（真实音源用）
  final String sourceId;  // 音源ID（真实音源用）

  const Song({
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.coverColor,
    required this.emoji,
    this.audioUrl = '',
    this.lyrics = const [],
    this.remoteId = '',
    this.sourceId = '',
  });
}

class SongLibrary {
  static const List<Song> all = [
    Song(title: '起风了', artist: '买辣椒也用券', album: '起风了', duration: '5:26', coverColor: Color(0xFF6C7A89), emoji: '🌤️', audioUrl: '${kAudioBase}1.mp3', lyrics: kLyricsA),
    Song(title: '孤勇者', artist: '陈奕迅', album: '孤勇者', duration: '4:15', coverColor: Color(0xFF2C3E50), emoji: '🦸', audioUrl: '${kAudioBase}2.mp3', lyrics: kLyricsB),
    Song(title: '晴天', artist: '周杰伦', album: '叶惠美', duration: '4:29', coverColor: Color(0xFF87CEEB), emoji: '☀️', audioUrl: '${kAudioBase}3.mp3', lyrics: kLyricsA),
    Song(title: '海阔天空', artist: 'Beyond', album: '乐与怒', duration: '5:26', coverColor: Color(0xFF34495E), emoji: '🌊', audioUrl: '${kAudioBase}9.mp3', lyrics: kLyricsC),
    Song(title: '稻香', artist: '周杰伦', album: '魔座杰', duration: '3:43', coverColor: Color(0xFFE8C37E), emoji: '🌾', audioUrl: '${kAudioBase}12.mp3', lyrics: kLyricsB),
    Song(title: '夜曲', artist: '周杰伦', album: '十一月的萧邦', duration: '3:48', coverColor: Color(0xFF4A3B5C), emoji: '🌙', audioUrl: '${kAudioBase}16.mp3', lyrics: kLyricsC),
    Song(title: '平凡之路', artist: '朴树', album: '猎户星座', duration: '5:05', coverColor: Color(0xFF8FA56D), emoji: '🛤️', audioUrl: '${kAudioBase}5.mp3', lyrics: kLyricsA),
    Song(title: '告白气球', artist: '周杰伦', album: '周杰伦的床边故事', duration: '3:35', coverColor: Color(0xFFF2A0A0), emoji: '🎈', audioUrl: '${kAudioBase}8.mp3', lyrics: kLyricsB),
  ];

  static List<Song> get recent => [all[0], all[1], all[2], all[3], all[6]];
  static List<Song> get exclusive => [all[4], all[5], all[7], all[2]];
  static List<Song> get newSongs => [all[1], all[6], all[0], all[5]];

  /// 按关键词真实搜索（歌名/歌手/专辑）。
  static List<Song> search(String q) {
    if (q.trim().isEmpty) return const [];
    final key = q.trim().toLowerCase();
    return all.where((s) =>
      s.title.toLowerCase().contains(key) ||
      s.artist.toLowerCase().contains(key) ||
      s.album.toLowerCase().contains(key)).toList();
  }
}

/// 歌词智能匹配：优先用歌曲自带歌词，缺失时按 genre 兜底。
class LyricMatcher {
  static List<LyricLine> match(Song song) {
    if (song.lyrics.isNotEmpty) return song.lyrics;
    return kLyricsC;
  }

  /// 根据当前播放进度返回当前歌词行下标。
  static int activeIndex(List<LyricLine> lines, Duration position) {
    var idx = 0;
    for (var i = 0; i < lines.length; i++) {
      if (position >= lines[i].time) idx = i;
    }
    return idx;
  }
}

class Playlist {
  final String name;
  final String subtitle;
  final String plays;
  final Color color;
  final String emoji;
  final List<Song> songs;
  const Playlist(this.name, this.subtitle, this.plays, this.color, this.emoji, this.songs);
}

class PlaylistLibrary {
  static final List<Playlist> hot = [
    Playlist('今日私藏', '治愈系 · 雨天专属', '25.6万', Color(0xFF7FB069), '🌿', SongLibrary.recent),
    Playlist('复古摇摆', '带你回到 Party Tonight', '18.2万', Color(0xFFB5654A), '🪩', SongLibrary.exclusive),
    Playlist('华语经典', '那些年的旋律', '96.7万', Color(0xFF4A90D9), '🎼', SongLibrary.all),
    Playlist('深夜emo', '一个人的时刻', '42.1万', Color(0xFF5C5C8A), '🌌', SongLibrary.newSongs),
  ];
}

class RankItem {
  final String title;
  final String artist;
  final int delta;
  final Color color;
  final String emoji;
  const RankItem(this.title, this.artist, this.delta, this.color, this.emoji);
}

class RankLibrary {
  static const List<RankItem> items = [
    RankItem('热歌榜', '网易云音乐', 0, Color(0xFFFF4D4D), '🔥'),
    RankItem('海屿你', '马頔·Crab', 1, Color(0xFF5D8AA8), '🏝️'),
    RankItem('我不难过', '孙燕姿·未曾', 2, Color(0xFFC9A227), '💔'),
    RankItem('稻香', '周杰伦', -1, Color(0xFF7FB069), '🌼'),
    RankItem('平凡之路', '朴树', 3, Color(0xFF8E6E9E), '🛤️'),
    RankItem('夜曲', '周杰伦', 1, Color(0xFF4A90D9), '🌙'),
    RankItem('晴天', '周杰伦', -2, Color(0xFFD98C8C), '☀️'),
    RankItem('孤勇者', '陈奕迅', 2, Color(0xFFC8A45C), '🦸'),
  ];
}
