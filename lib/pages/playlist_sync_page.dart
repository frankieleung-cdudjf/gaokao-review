import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';

class PlaylistSyncPage extends StatefulWidget {
  const PlaylistSyncPage({Key? key}) : super(key: key);

  @override
  State<PlaylistSyncPage> createState() => _PlaylistSyncPageState();
}

class _PlaylistSyncPageState extends State<PlaylistSyncPage> {
  final TextEditingController _link = TextEditingController();
  String _platform = '网易云音乐';
  bool _synced = false;

  static const List<String> _platforms = ['网易云音乐', 'QQ音乐', '酷狗音乐', '酷我音乐'];
  static const Map<String, Color> _platformColors = {
    '网易云音乐': Color(0xFFE8443F),
    'QQ音乐': Color(0xFF2EB872),
    '酷狗音乐': Color(0xFF2C7BE5),
    '酷我音乐': Color(0xFFFF8C00),
  };

  // 演示：模拟歌单元数据（仅歌名/歌手，不含音频），部分被音源覆盖
  final List<_SyncSong> _result = [
    _SyncSong('起风了', '买辣椒也用券', true),
    _SyncSong('晴天', '周杰伦', true),
    _SyncSong('孤勇者', '陈奕迅', true),
    _SyncSong('某独立音乐人作品', '独立音乐人', false),
    _SyncSong('稻香', '周杰伦', true),
    _SyncSong('小众现场版', '未收录歌手', false),
  ];

  void _doSync() {
    if (_link.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先粘贴歌单链接')));
      return;
    }
    setState(() => _synced = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已从$_platform解析歌单，匹配到 ${_result.where((s) => s.covered).length} 首可播放'), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final covered = _result.where((s) => s.covered).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('歌单同步'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(14)),
              child: const Text(
                '粘贴各平台歌单分享链接，同步歌单列表（仅歌名/歌手等公开信息）。播放由已启用的音源提供，音源未覆盖的歌曲会置灰。全程不下载、不传播受版权保护的音频文件。',
                style: TextStyle(fontSize: 11, color: Colors.white70, height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
            const Text('选择平台', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _platforms.map((p) {
                final active = p == _platform;
                return ChoiceChip(
                  label: Text(p, style: TextStyle(fontSize: 12, color: active ? Colors.white : Colors.white70)),
                  selected: active,
                  selectedColor: _platformColors[p],
                  backgroundColor: AppColors.surface,
                  onSelected: (_) => setState(() => _platform = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('歌单链接', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 10),
            TextField(
              controller: _link,
              decoration: InputDecoration(
                hintText: '粘贴 ${_platform} 歌单分享链接',
                filled: true,
                fillColor: AppColors.surface2,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _doSync,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(14)),
                child: const Center(child: Text('解析并同步歌单', style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w700))),
              ),
            ),
            const SizedBox(height: 24),
            if (_synced) ...[
              Row(
                children: [
                  const Text('同步结果', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  const Spacer(),
                  Text('可播放 $covered / ${_result.length}', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: _result.map((s) => _songRow(s)).toList(),
                ),
              ),
            ] else
              Container(
                padding: const EdgeInsets.symmetric(vertical: 50),
                child: const Center(child: Icon(Icons.queue_music, size: 50, color: Color(0xFFDDDDE3))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _songRow(_SyncSong s) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: s.covered ? AppColors.redSoft : AppColors.surface2,
        child: Icon(Icons.music_note, color: s.covered ? AppColors.red : Colors.grey, size: 18),
      ),
      title: Text(
        s.title,
        style: TextStyle(fontSize: 13, color: s.covered ? Colors.white : Colors.grey),
      ),
      subtitle: Text(
        s.artist,
        style: TextStyle(fontSize: 10, color: s.covered ? AppColors.textGrey : Colors.grey),
      ),
      trailing: s.covered
          ? const Icon(Icons.play_circle_outline, color: AppColors.red, size: 22)
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(10)),
              child: const Text('音源未覆盖', style: TextStyle(fontSize: 9, color: Colors.grey)),
            ),
      onTap: s.covered
          ? () {
              // 真实播放：优先匹配曲库同名歌曲，否则用可播放的示例音源构造。
              final matched = SongLibrary.all.indexWhere((x) => x.title == s.title);
              final song = matched >= 0
                  ? SongLibrary.all[matched]
                  : Song(title: s.title, artist: s.artist, album: '同步歌单', duration: '--:--',
                      coverColor: const Color(0xFF6C7A89), emoji: '🎵',
                      audioUrl: '${kAudioBase}1.mp3', lyrics: kLyricsA);
              audioService.playSong(song);
              Navigator.of(context).pop(); // 回到主界面，播放条已更新
            }
          : null,
    );
  }
}

class _SyncSong {
  final String title;
  final String artist;
  final bool covered;
  const _SyncSong(this.title, this.artist, this.covered);
}
