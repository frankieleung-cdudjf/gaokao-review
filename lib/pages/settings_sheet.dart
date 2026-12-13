import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';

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
                  const Text('设置', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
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
        title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.white)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
        onTap: onTap,
      );

  Widget _menuSwitch(String label, bool initial) {
    bool value = initial;
    return StatefulBuilder(builder: (context, setS) => ListTile(
      leading: const Icon(Icons.auto_awesome, color: AppColors.red, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.white)),
      trailing: Switch(value: value, onChanged: (v) => setS(() => value = v), activeColor: AppColors.red),
    ));
  }
}

/// 自定义源管理页
class SourceManagePage extends StatefulWidget {
  const SourceManagePage({Key? key}) : super(key: key);
  @override
  State<SourceManagePage> createState() => _SourceManagePageState();
}

class _SourceManagePageState extends State<SourceManagePage> {
  final List<_SourceItem> _items = [
    _SourceItem('长青 SVIP 源（二次修改复刻版）', 'v1.2.0 · 网易云 · QQ音乐 · 酷狗 · 解锁最高音质'),
    _SourceItem('长青 SVIP 源', 'v1.3.0 · SVIP'),
    _SourceItem('非菜刀', 'v5 · 群主要求请勿传播站名'),
    _SourceItem('fish_music', 'v1.10.0 · 大盘鸡小鱼'),
    _SourceItem('Hello World', 'v260925 · hello world'),
    _SourceItem('幻音音源', 'v3 · 网易云 · QQ音乐 · 酷狗'),
    _SourceItem('HYWmusic_公益版', 'v1.2.0 · Ryn'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('自定义源管理'), backgroundColor: AppColors.bg, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textDark), onPressed: () => Navigator.pop(context))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._items.map((s) => StatefulBuilder(builder: (context, setS) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(s.desc, style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
                    ],
                  ),
                ),
                Switch(value: s.on, activeColor: AppColors.red, onChanged: (v) => setS(() => s.on = v)),
              ],
            ),
          ))),
          const SizedBox(height: 10),
          ListTile(leading: const Icon(Icons.wifi_find, color: AppColors.red), title: const Text('检测延迟', style: TextStyle(fontSize: 13, color: Colors.white)), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('音源连通性检测：需配置音源接口后可用'), duration: Duration(seconds: 2)));
          }),
          ListTile(leading: const Icon(Icons.folder_open, color: AppColors.red), title: const Text('本地导入', style: TextStyle(fontSize: 13, color: Colors.white)), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('本地导入：请选择合规的音源配置文件'), duration: Duration(seconds: 2)));
          }),
          ListTile(leading: const Icon(Icons.link, color: AppColors.red), title: const Text('在线导入', style: TextStyle(fontSize: 13, color: Colors.white)), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('在线导入：请输入合规音源地址'), duration: Duration(seconds: 2)));
          }),
        ],
      ),
    );
  }
}

class _SourceItem {
  final String name;
  final String desc;
  bool on;
  _SourceItem(this.name, this.desc, {this.on = true});
}
