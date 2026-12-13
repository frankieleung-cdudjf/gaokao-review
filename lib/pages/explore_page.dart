import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';

class ExplorePage extends StatefulWidget {
  final VoidCallback onOpenPlayer;
  const ExplorePage({Key? key, required this.onOpenPlayer}) : super(key: key);

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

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

  @override
  Widget build(BuildContext context) {
    final results = SongLibrary.search(_query);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text('探索', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(12)),
                child: TextField(
                  controller: _search,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: '搜索歌曲、歌手、专辑',
                    hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGrey),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.close, size: 18, color: AppColors.textGrey), onPressed: () => _search.clear())
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 真实搜索结果：输入即过滤
            if (_query.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('搜索结果 · ${results.length} 首', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              const SizedBox(height: 6),
              if (results.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 30), child: Center(child: Text('没有找到相关歌曲', style: TextStyle(color: AppColors.textGrey, fontSize: 13))))
              else
                Column(children: results.map((s) => _resultTile(context, s)).toList()),
            ] else ...[
              _buildHotTags(),
              const SizedBox(height: 24),
              _buildPlaylistCarousel(),
              const SizedBox(height: 24),
              _buildRanking(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultTile(BuildContext context, Song song) {
    final ps = PlayerState.of(context);
    return ListTile(
      onTap: () {
        ps.onPlaySong(song);
        widget.onOpenPlayer();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      leading: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: song.coverColor, borderRadius: BorderRadius.circular(9)),
        child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 22))),
      ),
      title: Text(song.title, style: const TextStyle(fontSize: 14, color: Colors.white)),
      subtitle: Text('${song.artist} · ${song.album}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
      trailing: const Icon(Icons.play_arrow, color: AppColors.red, size: 22),
    );
  }

  Widget _buildHotTags() {
    final tags = ['周杰伦', '陈奕迅', 'Beyond', '朴树', '孤勇者'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: tags.map((t) {
          return GestureDetector(
            onTap: () => _search.text = t,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(16)),
              child: Text(t, style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPlaylistCarousel() {
    final ps = PlayerState.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            const Text('热门歌单', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const Spacer(),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 175,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: PlaylistLibrary.hot.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final p = PlaylistLibrary.hot[i];
              return GestureDetector(
                onTap: () {
                  ps.onPlayQueue(p.songs, 0);
                  widget.onOpenPlayer();
                },
                child: SizedBox(
                  width: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            color: p.color,
                            child: Stack(
                              children: [
                                Center(child: Text(p.emoji, style: const TextStyle(fontSize: 48))),
                                Positioned(right: 6, top: 6, child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)),
                                  child: Text('▶ ${p.plays}', style: const TextStyle(fontSize: 9, color: Colors.white)),
                                )),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(p.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(p.subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRanking(BuildContext context) {
    final ps = PlayerState.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            const Text('排行榜', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const Spacer(),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
          ]),
        ),
        const SizedBox(height: 8),
        ...List.generate(RankLibrary.items.length, (i) {
          final r = RankLibrary.items[i];
          return ListTile(
            onTap: () {
              final song = SongLibrary.all[i % SongLibrary.all.length];
              ps.onPlaySong(song);
              widget.onOpenPlayer();
            },
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            leading: SizedBox(
              width: 24,
              child: Text('${i + 1}', style: const TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            title: Row(
              children: [
                Container(width: 28, height: 28, decoration: BoxDecoration(color: r.color, borderRadius: BorderRadius.circular(7)), child: Center(child: Text(r.emoji, style: const TextStyle(fontSize: 14)))),
                const SizedBox(width: 8),
                Expanded(child: Text(r.title, style: const TextStyle(fontSize: 13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            subtitle: Padding(padding: const EdgeInsets.only(left: 36), child: Text(r.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey))),
            trailing: r.delta == 0
                ? Text(r.emoji, style: const TextStyle(fontSize: 14))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(r.delta > 0 ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: r.delta > 0 ? AppColors.red : Colors.green),
                      Text(r.delta.abs().toString(), style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                    ],
                  ),
          );
        }),
      ],
    );
  }
}
