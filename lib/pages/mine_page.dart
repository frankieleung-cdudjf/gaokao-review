import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../main.dart';
import '../data.dart';
import '../services/download_service.dart';
import 'playlist_sync_page.dart';

class MinePage extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const MinePage({Key? key, required this.onOpenSettings}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 130),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  CircleAvatar(radius: 30, backgroundColor: AppColors.surface2, child: Icon(Icons.person, color: AppColors.red, size: 30)),
                  SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('未登录', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                      SizedBox(height: 4),
                      Text('登录后同步你的歌单', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                    ],
                  ),
                ],
              ),
            ),
            _group([
              _tile(Icons.link, '歌单同步', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlaylistSyncPage()));
              }),
              _tile(Icons.download_outlined, '下载管理', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DownloadPage()));
              }),
              _tile(Icons.favorite_border, '我的收藏', () {
                audioService.playQueue(SongLibrary.exclusive, 0);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已播放「我的收藏」队列'), duration: Duration(seconds: 2)));
              }),
              _tile(Icons.queue_music, '最近播放', () {
                audioService.playQueue(SongLibrary.recent, 0);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已播放「最近播放」队列'), duration: Duration(seconds: 2)));
              }),
            ]),
            const SizedBox(height: 16),
            _group([
              _tile(Icons.settings_outlined, '设置', onOpenSettings),
              _tile(Icons.storage_outlined, '存储空间', () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StoragePage()));
              }),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _group(List<Widget> children) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(children: children),
      );

  Widget _tile(IconData icon, String label, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.red, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
        onTap: onTap,
      );
}

/// 下载管理页
class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);
  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  List<File> _files = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final files = await DownloadService.instance.listDownloads();
    if (mounted) setState(() { _files = files; _loading = false; });
  }

  void _share(File file) {
    Share.shareXFiles([XFile(file.path)], subject: '分享音频');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('下载管理'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.red))
          : _files.isEmpty
              ? const Center(child: Text('暂无下载，去播放页点下载按钮', style: TextStyle(color: AppColors.textGrey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _files.length,
                  itemBuilder: (_, i) {
                    final file = _files[i];
                    final name = file.path.split('/').last.replaceAll('.mp3', '');
                    final size = (file.lengthSync() / 1024 / 1024).toStringAsFixed(1);
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        leading: const CircleAvatar(backgroundColor: AppColors.redSoft, child: Icon(Icons.audiotrack, color: AppColors.red)),
                        title: Text(name, style: const TextStyle(fontSize: 13, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('已下载 · $size MB', style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                        trailing: IconButton(
                          icon: const Icon(Icons.ios_share, color: AppColors.red),
                          tooltip: '导出/分享',
                          onPressed: () => _share(file),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

/// 存储空间页
class StoragePage extends StatelessWidget {
  const StoragePage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final rows = [
      _RowData('已下载', '119.3 MB'),
      _RowData('下载音质', '随播放音质'),
      _RowData('歌曲缓存', '1.51 GB'),
      _RowData('图片缓存', '266.5 MB'),
      _RowData('网络缓存', '4.3 MB'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('存储空间'), backgroundColor: AppColors.surface, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('本机存储', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 6),
                const Text('已用 253.36 GB，共 255.36 GB', style: TextStyle(fontSize: 10, color: AppColors.textGrey)),
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: 0.99, color: AppColors.red, backgroundColor: const Color(0xFFEEEef2))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: rows.map((r) => ListTile(title: Text(r.label, style: const TextStyle(fontSize: 13, color: AppColors.textDark)), trailing: Text(r.value, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)))).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowData {
  final String label;
  final String value;
  const _RowData(this.label, this.value);
}
