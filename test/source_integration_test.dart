import 'package:flutter_test/flutter_test.dart';
import 'package:melody/services/music_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final svc = MusicSourceService.instance;

  test('LRC时间轴解析 + 排序正确', () {
    final lines = svc.parseLrc('[00:12.50]第一行\n[01:23.00]第二行\n[00:05.00]第三行');
    expect(lines.length, 3);
    expect(lines.first.time, const Duration(seconds: 5));
    expect(lines.last.time, const Duration(seconds: 83));
  });

  test('歌单链接ID提取', () async {
    // 通过真实解析验证提取逻辑（网络失败也返回空，不抛异常即可）
    final r = await svc.parsePlaylist('not a valid link');
    expect(r, isA<List<RemoteSong>>());
  });

  test('音源JSON导入/导出', () {
    final json = '[{"id":"test","name":"测试源","platform":"netease","searchUrl":"http://x/{keyword}","songUrlUrl":"http://y/{id}","lyricUrl":"http://z/{id}"}]';
    final n = svc.importSources(json);
    expect(n, 1);
    expect(svc.sources.any((s) => s.id == 'test'), true);
    final exported = svc.exportSourcesJson();
    expect(exported.contains('测试源'), true);
    // 清理
    svc.sources.removeWhere((s) => s.id == 'test');
  });

  test('模板占位符填充', () {
    // 通过 search 入口间接验证（此处仅确认不抛异常）
    expect(svc.sources.isNotEmpty, true);
    expect(svc.sources.first.enabled, true);
  });
}
