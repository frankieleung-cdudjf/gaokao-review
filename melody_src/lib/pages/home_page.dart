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
        padding: const EdgeInsets.only(bottom: 130),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('推荐', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textDark)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('专属精选推荐', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
            ),
            const SizedBox(height: 16),
            _buildBannerCarousel(),
            const SizedBox(height: 24),
            _buildModeGrid(context),
            const SizedBox(height: 28),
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
                  ? const LinearGradient(colors: [Color(0xFFD8D8DC), Color(0xFFF0F0F2)])
                  : const LinearGradient(colors: [Color(0xFF2B2B2B), Color(0xFF4A4A4A)]),
            ),
            child: Stack(
              children: [
                if (i == 1)
                  const Positioned(right: -10, top: 10, child: Text('🦋', style: TextStyle(fontSize: 100))),
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (i == 1) const Text('专属推荐', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      Text(i == 1 ? '每日推荐' : '为你精选', style: TextStyle(color: i == 1 ? Colors.white : AppColors.textDark, fontSize: 17, fontWeight: FontWeight.w700)),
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
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(Icons.music_note, size: 16, color: AppColors.textDark), SizedBox(width: 6), Text('听歌模式', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))]),
          const SizedBox(height: 14),
          SizedBox(
            height: 130,
            child: GridView.count(
              crossAxisCount: 6,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
              children: modes.map((m) {
                return GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('进入「${m.name}」模式'), duration: const Duration(seconds: 1))),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [m.color.withOpacity(0.9), m.color.withOpacity(0.6)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(m.icon, color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(m.name, style: const TextStyle(fontSize: 9, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Song> songs) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.repeat, size: 16, color: AppColors.red),
                const SizedBox(width: 6),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Column(
            children: songs.map((s) => _songTile(context, s)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _songTile(BuildContext context, Song song) {
    final ps = PlayerState.of(context);
    final isCurrent = ps.current.title == song.title;
    return ListTile(
      onTap: () {
        ps.onPlaySong(song);
        onOpenPlayer();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: song.coverColor, borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 22))),
      ),
      title: Text(song.title, style: TextStyle(fontSize: 14, fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500, color: isCurrent ? AppColors.red : AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${song.artist} · ${song.album}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(song.duration, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
    );
  }
}

class _Mode {
  final String name;
  final IconData icon;
  final Color color;
  const _Mode(this.name, this.icon, this.color);
}
