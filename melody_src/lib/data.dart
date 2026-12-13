import 'package:flutter/material.dart';

class Song {
  final String title;
  final String artist;
  final String album;
  final String duration;
  final Color coverColor;
  final String emoji;
  final String audioUrl;
  final List<String> lyrics;

  const Song({
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.coverColor,
    required this.emoji,
    this.audioUrl = '',
    this.lyrics = const [],
  });
}

/// 示例音频（公有领域/自由授权的测试音频），仅用于让下载链路真实跑通。
/// 实际接入音源后，替换为音源返回的合法 URL 即可。
const String kDemoAudioUrl = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

/// 演示歌词（原创占位文本，接入歌词源后替换为真实匹配结果）。
const List<String> kDemoLyrics = [
  '♪ 前奏 ♪',
  '这一路走来 光影交错',
  '风穿过街角 吹散了寂寞',
  '那些年少的梦 还鲜明如昨',
  '在心底轻轻 唱着这首歌',
  '♪ 间奏 ♪',
  '时间不停留 岁月如梭',
  '幸好有旋律 陪伴着我',
  '无论明天 去向何方',
  '这首歌 会记得 你我',
  '♪ 尾声 ♪',
];

class SongLibrary {
  static const List<Song> all = [
    Song(title: '起风了', artist: '买辣椒也用券', album: '起风了', duration: '5:26', coverColor: Color(0xFF6C7A89), emoji: '🌤️', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '孤勇者', artist: '陈奕迅', album: '孤勇者', duration: '4:15', coverColor: Color(0xFF2C3E50), emoji: '🦸', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '晴天', artist: '周杰伦', album: '叶惠美', duration: '4:29', coverColor: Color(0xFF87CEEB), emoji: '☀️', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '海阔天空', artist: 'Beyond', album: '乐与怒', duration: '5:26', coverColor: Color(0xFF34495E), emoji: '🌊', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '稻香', artist: '周杰伦', album: '魔座杰', duration: '3:43', coverColor: Color(0xFFE8C37E), emoji: '🌾', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '夜曲', artist: '周杰伦', album: '十一月的萧邦', duration: '3:48', coverColor: Color(0xFF4A3B5C), emoji: '🌙', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '平凡之路', artist: '朴树', album: '猎户星座', duration: '5:05', coverColor: Color(0xFF8FA56D), emoji: '🛤️', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
    Song(title: '告白气球', artist: '周杰伦', album: '周杰伦的床边故事', duration: '3:35', coverColor: Color(0xFFF2A0A0), emoji: '🎈', audioUrl: kDemoAudioUrl, lyrics: kDemoLyrics),
  ];

  static List<Song> get recent => [all[0], all[1], all[2], all[3], all[6]];
  static List<Song> get exclusive => [all[4], all[5], all[7], all[2]];
  static List<Song> get newSongs => [all[1], all[6], all[0], all[5]];
}

class Playlist {
  final String name;
  final String subtitle;
  final String plays;
  final Color color;
  final String emoji;
  const Playlist(this.name, this.subtitle, this.plays, this.color, this.emoji);
}

class PlaylistLibrary {
  static const List<Playlist> hot = [
    Playlist('今日私藏', '治愈系 · 雨天专属', '25.6万', Color(0xFF7FB069), '🌿'),
    Playlist('复古摇摆', '带你回到 Party Tonight', '18.2万', Color(0xFFB5654A), '🪩'),
    Playlist('华语经典', '那些年的旋律', '96.7万', Color(0xFF4A90D9), '🎼'),
    Playlist('深夜emo', '一个人的时刻', '42.1万', Color(0xFF5C5C8A), '🌌'),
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
    RankItem('菊 dfs', '周杰伦', -1, Color(0xFF7FB069), '🌼'),
    RankItem('99', 'TizzyT·99', 3, Color(0xFF8E6E9E), '9️⃣'),
    RankItem('愿与愁', '林俊杰·愿与愁', 1, Color(0xFF4A90D9), '🍃'),
    RankItem('还是会想你', '林达浪/h3R3', -2, Color(0xFFD98C8C), '💭'),
    RankItem('天龙八部之宿敌', '许嵩·天龙八部', 2, Color(0xFFC8A45C), '⚔️'),
  ];
}
