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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 130),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text('探索', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 42,
                decoration: BoxDecoration(color: const Color(0xFFEEEef2), borderRadius: BorderRadius.circular(14)),
                child: TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    hintText: '搜索歌曲、歌手、专辑、歌单',
                    prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textGrey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 11),
                  ),
                  onSubmitted: (v) {
                    if (v.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('搜索：$v'), duration: const Duration(seconds: 1)));
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildHotTags(),
            const SizedBox(height: 24),
            _buildPlaylistCarousel(),
            const SizedBox(height: 24),
            _buildRanking(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHotTags() {
    final tags = ['孤独患者翻唱本山', '我不难过 李荣浩', '恋爱的条件', '周杰伦经典', '治愈系'];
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
              decoration: BoxDecoration(color: AppColors.pink, borderRadius: BorderRadius.circular(16)),
              child: Text(t, style: const TextStyle(fontSize: 12, color: AppColors.red)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPlaylistCarousel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [Text('热门歌单', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), Spacer(), Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey)]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: PlaylistLibrary.hot.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final p = PlaylistLibrary.hot[i];
              return SizedBox(
                width: 130,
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
                              Positioned(right: 6, top: 6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)), child: Text('▶ ${p.plays}', style: const TextStyle(fontSize: 9, color: Colors.white)))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(p.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(p.subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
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
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [Text('排行榜', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), Spacer(), Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey)]),
        ),
        const SizedBox(height: 8),
        ...List.generate(RankLibrary.items.length, (i) {
          final r = RankLibrary.items[i];
          final rank = i == 0 ? '' : '${i}';
          return ListTile(
            onTap: () {
              final song = SongLibrary.all[i % SongLibrary.all.length];
              ps.onPlaySong(song);
              widget.onOpenPlayer();
            },
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            leading: SizedBox(
              width: 24,
              child: Text(rank, style: const TextStyle(fontSize: 14, color: AppColors.textDark, fontWeight: FontWeight.w600)),
            ),
            title: Row(
              children: [
                Container(width: 26, height: 26, decoration: BoxDecoration(color: r.color, borderRadius: BorderRadius.circular(6)), child: Center(child: Text(r.emoji, style: const TextStyle(fontSize: 13)))),
                const SizedBox(width: 8),
                Expanded(child: Text(r.title, style: const TextStyle(fontSize: 13, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            subtitle: Padding(padding: const EdgeInsets.only(left: 34), child: Text(r.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey))),
            trailing: r.delta == 0
                ? Text(r.emoji, style: const TextStyle(fontSize: 14))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(r.delta > 0 ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: r.delta > 0 ? Colors.red : Colors.green),
                      Text(r.delta.abs().toString(), style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                    ],
                  ),
          );
        }),
      ],
    );
  }
}
