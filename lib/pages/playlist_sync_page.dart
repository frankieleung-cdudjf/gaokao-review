import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';
import '../services/music_source.dart';
import '../services/audio_service.dart';
import '../widgets/apple_motion.dart';

class PlaylistSyncPage extends StatefulWidget {
  const PlaylistSyncPage({Key? key}) : super(key: key);

  @override
  State<PlaylistSyncPage> createState() => _PlaylistSyncPageState();
}

class _PlaylistSyncPageState extends State<PlaylistSyncPage> {
  final TextEditingController _link = TextEditingController();
  List<RemoteSong> _result = [];
  bool _loading = false;
  bool _synced = false;

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  Future<void> _doSync() async {
    final link = _link.text.trim();
    if (link.isEmpty) {
      _toast('请先粘贴歌单分享链接');
      return;
    }
    setState(() { _loading = true; _synced = false; });
    final songs = await MusicSourceService.instance.parsePlaylist(link);
    if (mounted) {
      setState(() { _result = songs; _loading = false; _synced = true; });
      if (songs.isEmpty) {
        _toast('未能解析该链接，请确认是网易云歌单链接且格式正确');
      } else {
        _toast('真实解析成功：${songs.length} 首曲目');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('歌单同步'),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(14)),
            child: const Text('粘贴网易云歌单分享链接，真实解析歌单曲目（仅公开元数据）。播放由已启用音源提供，点击曲目即可播放。全程不下载受版权保护的音频文件。',
              style: TextStyle(fontSize: 11, color: Colors.white70, height: 1.5)),
          ),
          const SizedBox(height: 16),
          const Text('歌单链接', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 10),
          TextField(
            controller: _link,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: '例如：https://music.163.com/playlist?id=864122087',
              hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 11),
              filled: true, fillColor: AppColors.surface2,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 14),
          PressScale(
            onTap: _doSync,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(14)),
              child: Center(child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('真实解析并同步歌单', style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w700))),
            ),
          ),
          const SizedBox(height: 24),
          if (_synced) ...[
            Row(children: [
              const Text('同步结果', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              const Spacer(),
              Text('${_result.length} 首', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
            ]),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
              child: Column(children: _result.map((s) => _songRow(s)).toList()),
            ),
          ] else
            const Padding(padding: EdgeInsets.symmetric(vertical: 50),
              child: Center(child: Icon(Icons.queue_music, size: 50, color: AppColors.textGrey))),
        ]),
      ),
    );
  }

  Widget _songRow(RemoteSong s) {
    return PressScale(
      onTap: () async {
        final lyrics = await MusicSourceService.instance.getLyrics(s);
        await audioService.playSong(s.toSong(audioUrl: '', lyrics: lyrics));
        if (!mounted) return;
        Navigator.of(context).pop();
      },
      child: ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.surface2,
          child: const Icon(Icons.music_note, color: AppColors.red, size: 18)),
        title: Text(s.title, style: const TextStyle(fontSize: 13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(s.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.play_circle_outline, color: AppColors.red, size: 22),
      ),
    );
  }
}
