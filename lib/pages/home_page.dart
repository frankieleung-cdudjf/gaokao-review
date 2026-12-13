import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onOpenPlayer;
  const HomePage({Key? key, required this.onOpenPlayer}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 2),
              child: Text('音乐', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('为你精选', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
            ),
            const SizedBox(height: 18),
            _buildBannerCarousel(),
            const SizedBox(height: 26),
            _buildModeGrid(context),
            const SizedBox(height: 26),
            _buildSection(context, '近期热播', SongLibrary.recent),
            _buildSection(context, '专属好歌', SongLibrary.exclusive),
            _buildSection(context, '新歌速递', SongLibrary.newSongs),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCarousel() {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 2,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 260,
            decoration: BoxDecoration(
              gradient: i == 0
                  ? const LinearGradient(colors: [Color(0xFFE8E8EC), Color(0xFFF5F5F7)])
                  : const LinearGradient(colors: [Color(0xFFF8C9C9), Color(0xFFF0A0A8)]),
            ),
            child: Stack(
              children: [
                if (i == 1)
                  const Positioned(right: -8, top: 6, child: Text('🦋', style: TextStyle(fontSize: 92))),
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (i == 1) const Text('为你推荐', style: TextStyle(color: AppColors.red, fontSize: 10, letterSpacing: 1)),
                      Text(i == 1 ? '每日推荐' : '为你精选', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeGrid(BuildContext context) {
    final ps = PlayerState.of(context);
    final modes = [
      _Mode('私人漫游', Icons.explore, Colors.green),
      _Mode('睡眠模式', Icons.nightlight_round, Colors.indigo),
      _Mode('氛围', Icons.waves, Colors.blue),
      _Mode('解压', Icons.self_improvement, Colors.orange),
      _Mode('运动', Icons.directions_run, Colors.red),
      _Mode('驾驶', Icons.drive_eta, Colors.teal),
      _Mode('学习', Icons.school, Colors.deepPurple),
      _Mode('亲子', Icons.child_care, Colors.pink),
      _Mode('工作', Icons.work, Colors.blueGrey),
      _Mode('Bar', Icons.local_bar, Colors.amber),
      _Mode('Electro', Icons.audiotrack, Colors.cyan),
      _Mode('深夜', Icons.dark_mode, Colors.purple),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: const [
            Icon(Icons.music_note, size: 17, color: AppColors.red),
            SizedBox(width: 6),
            Text('听歌模式', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          ]),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.0,
            children: modes.map((m) {
              return GestureDetector(
                // 真实动作：点模式即按该模式播放一个歌曲队列
                onTap: () {
                  final songs = SongLibrary.all;
                  ps.onPlayQueue(songs, modes.indexOf(m) % songs.length);
                  onOpenPlayer();
                },
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [m.color.withOpacity(0.95), m.color.withOpacity(0.55)]),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(m.icon, color: Colors.white, size: 26),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(m.name, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Song> songs) {
    final ps = PlayerState.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.music_note, size: 16, color: AppColors.red),
                const SizedBox(width: 6),
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Column(children: songs.map((s) => _songTile(context, ps, s)).toList()),
        ],
      ),
    );
  }

  Widget _songTile(BuildContext context, PlayerState ps, Song song) {
    final isCurrent = ps.current.title == song.title;
    return ListTile(
      onTap: () {
        ps.onPlaySong(song);
        onOpenPlayer();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: song.coverColor, borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 24))),
      ),
      title: Text(song.title, style: TextStyle(fontSize: 14,
        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
        color: isCurrent ? AppColors.red : AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${song.artist} · ${song.album}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: isCurrent
          ? const Icon(Icons.equalizer, color: AppColors.red, size: 18)
          : Text(song.duration, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
    );
  }
}

class _Mode {
  final String name;
  final IconData icon;
  final Color color;
  const _Mode(this.name, this.icon, this.color);
}
