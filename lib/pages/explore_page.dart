import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';
import '../services/music_source.dart';
import '../services/audio_service.dart';
import '../widgets/apple_motion.dart';

class ExplorePage extends StatefulWidget {
  final VoidCallback onOpenPlayer;
  const ExplorePage({Key? key, required this.onOpenPlayer}) : super(key: key);

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  List<RemoteSong> _results = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (mounted) setState(() => _query = _search.text);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _doSearch(String key) async {
    if (key.trim().isEmpty) return;
    setState(() => _searching = true);
    final r = await MusicSourceService.instance.search(key.trim());
    if (mounted) setState(() { _results = r; _searching = false; });
  }

  Future<void> _play(RemoteSong remote) async {
    setState(() => _searching = true);
    final lyrics = await MusicSourceService.instance.getLyrics(remote);
    final song = remote.toSong(audioUrl: '', lyrics: lyrics);
    if (mounted) setState(() => _searching = false);
    await audioService.playSong(song);
    widget.onOpenPlayer();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 150),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 16),
              child: Text('探索', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            ),
            // 搜索框
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                child: TextField(
                  controller: _search,
                  style: const TextStyle(color: AppColors.textDark, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: '搜索歌曲、歌手、专辑、歌单',
                    hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGrey),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.close, size: 18, color: AppColors.textGrey), onPressed: () => _search.clear())
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onSubmitted: _doSearch,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_query.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(children: [
                  Text('搜索结果${_results.isNotEmpty ? " · ${_results.length} 首" : ""}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  const Spacer(),
                  if (_searching)
                    const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.red)),
                ]),
              ),
              const SizedBox(height: 8),
              if (!_searching && _results.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text('按回车搜索真实音源', style: TextStyle(color: AppColors.textGrey, fontSize: 13))))
              else
                Column(children: _results.map((s) => _resultTile(s)).toList()),
            ] else ...[
              _buildHotTags(),
              const SizedBox(height: 26),
              _buildRanking(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultTile(RemoteSong s) {
    return PressScale(
      onTap: () => _play(s),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
        leading: Container(width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(9)),
          child: const Center(child: Icon(Icons.music_note, color: AppColors.red, size: 20))),
        title: Text(s.title, style: const TextStyle(fontSize: 14, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${s.artist} · ${s.album}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.play_arrow, color: AppColors.red, size: 22),
      ),
    );
  }

  Widget _buildHotTags() {
    final tags = ['慌啥子嘛赵本山', '我不难过 李荣浩', '恋爱的条件', '邓紫棋经典', '周杰伦'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: tags.map((t) =>
          PressScale(
            onTap: () { _search.text = t; _doSearch(t); },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: AppColors.pink, borderRadius: BorderRadius.circular(18)),
              child: Text(t, style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w500)),
            ),
          )).toList()),
      ),
    );
  }

  Widget _buildRanking() {
    final ranks = RankLibrary.items;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: const [
          Text('排行榜', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 20, color: AppColors.textDark),
        ]),
      ),
      const SizedBox(height: 12),
      ...List.generate(ranks.length, (i) {
        final r = ranks[i];
        final song = SongLibrary.all[i % SongLibrary.all.length];
        return PressScale(
          onTap: () { audioService.playSong(song); widget.onOpenPlayer(); },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            child: Row(children: [
              // 左侧专辑封面
              Container(width: 46, height: 46,
                decoration: BoxDecoration(color: r.color, borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text(r.emoji, style: const TextStyle(fontSize: 22)))),
              const SizedBox(width: 12),
              // 歌名 + 歌手
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(r.artist, style: const TextStyle(fontSize: 11, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              // 排名 + 红箭头百分比
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (i > 0) Text('$i', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                if (r.delta != 0) Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.arrow_upward, size: 10, color: AppColors.red),
                  Text('${r.delta.abs() * 23 + 17}%', style: const TextStyle(fontSize: 10, color: AppColors.red)),
                ]) else const Icon(Icons.chevron_right, size: 16, color: AppColors.red),
              ]),
              const SizedBox(width: 12),
              // 右侧彩色小图
              Container(width: 46, height: 46,
                decoration: BoxDecoration(color: song.coverColor, borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 20)))),
            ]),
          ),
        );
      }),
    ]);
  }
}
