import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/music_source.dart';

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({Key? key}) : super(key: key);

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  final Map<String, bool> _sources = {
    'QQ音乐': true,
    '网易云音乐': true,
    '酷狗音乐': true,
    '汽水音乐': true,
    '波点音乐': false,
  };

  static const Map<String, Color> _colors = {
    'QQ音乐': Color(0xFF2EB872),
    '网易云音乐': Color(0xFFE8443F),
    '酷狗音乐': Color(0xFF2C7BE5),
    '汽水音乐': Color(0xFF3AB54A),
    '波点音乐': Color(0xFF6B7280),
  };

  void _hint(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  const Text('设置', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(18)),
                      child: const Text('完成', style: TextStyle(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Container(
                    decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: _sources.keys.map((name) {
                        final enabled = _sources[name] ?? false;
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: enabled
                                  ? [_colors[name]!.withOpacity(0.85), _colors[name]!.withOpacity(0.55)]
                                  : [Colors.grey.shade300, Colors.grey.shade200],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(radius: 15, backgroundColor: Colors.white24, child: Text(name[0], style: const TextStyle(color: Colors.white, fontSize: 13))),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w700)),
                                    Text(enabled ? '已连接 · 会员可用' : '未连接', style: const TextStyle(fontSize: 10, color: Colors.white70)),
                                  ],
                                ),
                              ),
                              Icon(enabled ? Icons.check_circle : Icons.remove_circle_outline, color: Colors.white, size: 20),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _menuGroup([
                    _menuTile(Icons.login, '登录账号', () => _hint('音源登录需在「自定义源管理」中配置合规音源后使用')),
                    _menuTile(Icons.ios_share, '导出配置到剪贴板', () async {
                      await Clipboard.setData(ClipboardData(text: ' Melody 音源配置：\n' + _sources.entries.map((e) => '${e.key}: ${e.value ? "启用" : "停用"}').join('\n')));
                      _hint('配置已复制到剪贴板');
                    }),
                    _menuTile(Icons.content_paste, '从剪贴板导入配置', () async {
                      final data = await Clipboard.getData(Clipboard.kTextPlain);
                      _hint(data?.text?.isNotEmpty == true ? '已读取剪贴板内容，请在音源管理中配置' : '剪贴板为空');
                    }),
                  ]),
                  const SizedBox(height: 16),
                  _menuGroup([
                    _menuTile(Icons.tune, '通用', () => _hint('通用设置：深色主题、Apple Music 风格')),
                    _menuSwitch('AutoMix', true),
                    _menuTile(Icons.source, '自定义源管理', () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SourceManagePage()));
                    }),
                    _menuTile(Icons.extension, '插件', () => _hint('插件功能需接入合规音源后开放')),
                  ]),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuGroup(List<Widget> children) => Container(
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(18)),
        child: Column(children: children),
      );

  Widget _menuTile(IconData icon, String label, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.red, size: 20),
        title: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
        onTap: onTap,
      );

  Widget _menuSwitch(String label, bool initial) {
    bool value = initial;
    return StatefulBuilder(builder: (context, setS) => ListTile(
      leading: const Icon(Icons.auto_awesome, color: AppColors.red, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
      trailing: Switch(value: value, onChanged: (v) => setS(() => value = v), activeColor: AppColors.red),
    ));
  }
}

/// 自定义源管理页 —— 真实音源配置（可导入/启用/停用）
class SourceManagePage extends StatefulWidget {
  const SourceManagePage({Key? key}) : super(key: key);
  @override
  State<SourceManagePage> createState() => _SourceManagePageState();
}

class _SourceManagePageState extends State<SourceManagePage> {
  final _svc = MusicSourceService.instance;
  final _importCtrl = TextEditingController();

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('导入音源配置', style: TextStyle(color: Colors.white, fontSize: 17)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('粘贴音源 JSON 配置（支持数组）。字段：id/name/searchUrl/playlistUrl/songUrlUrl/lyricUrl/platform',
              style: TextStyle(color: AppColors.textGrey, fontSize: 11)),
            const SizedBox(height: 10),
            TextField(
              controller: _importCtrl,
              maxLines: 6,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: InputDecoration(
                hintText: '[{"id":"x","name":"我的音源","platform":"netease","searchUrl":"...","songUrlUrl":"...","lyricUrl":"..."}]',
                hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 10),
                filled: true, fillColor: AppColors.surface2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(onPressed: () {
            try {
              final n = _svc.importSources(_importCtrl.text);
              Navigator.pop(context);
              setState(() {});
              _toast(n > 0 ? '成功导入 $n 个音源' : '未识别到有效音源');
            } catch (e) {
              _toast('导入失败：JSON 格式错误');
            }
          }, child: const Text('导入', style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('音源管理'),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(icon: const Icon(Icons.ios_share, color: Colors.white), tooltip: '导出配置',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _svc.exportSourcesJson()));
              _toast('音源配置已复制到剪贴板');
            }),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(12)),
            child: const Text('音源 = 一组公开 HTTP 接口模板（搜索/歌单/播放/歌词）。启用后搜索与播放会真实调用这些接口。仅获取公开元数据与音源返回的合法播放地址，不破解任何版权保护。',
              style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.5)),
          ),
          const SizedBox(height: 16),
          const Padding(padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text('已配置音源', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
          ..._svc.sources.map((src) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              CircleAvatar(radius: 16, backgroundColor: Colors.grey.shade800,
                child: Text(src.name[0], style: const TextStyle(color: Colors.white, fontSize: 13))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(src.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 3),
                Text('${src.platform} · 搜索${src.searchUrl.isNotEmpty ? "✓" : "✗"} 播放${src.songUrlUrl.isNotEmpty ? "✓" : "✗"} 歌词${src.lyricUrl.isNotEmpty ? "✓" : "✗"}',
                  style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
              ])),
              Switch(value: src.enabled, activeColor: AppColors.red,
                onChanged: (v) => setState(() => src.enabled = v)),
            ]),
          )).toList(),
          const SizedBox(height: 10),
          ListTile(leading: const Icon(Icons.content_paste, color: AppColors.red),
            title: const Text('从剪贴板导入音源 JSON', style: TextStyle(fontSize: 13, color: Colors.white)),
            onTap: _showImportDialog),
          ListTile(leading: const Icon(Icons.wifi_find, color: AppColors.red),
            title: const Text('检测已启用音源', style: TextStyle(fontSize: 13, color: Colors.white)),
            onTap: () async {
              final r = await _svc.search('测试');
              _toast('音源连通性：${r.isEmpty ? "无响应，请检查接口" : "正常，返回 ${r.length} 条"}');
            }),
        ],
      ),
    );
  }
}
