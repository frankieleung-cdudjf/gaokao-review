import 'package:flutter_test/flutter_test.dart';
import 'package:melody/data.dart';

void main() {
  group('真实逻辑验证', () {
    test('搜索：按歌名真实过滤', () {
      final r = SongLibrary.search('晴天');
      expect(r.length, 1);
      expect(r.first.title, '晴天');
    });
    test('搜索：按歌手真实过滤（周杰伦多首）', () {
      final r = SongLibrary.search('周杰伦');
      expect(r.length, greaterThan(1));
    });
    test('搜索：无结果返回空', () {
      expect(SongLibrary.search('不存在的歌xyz').isEmpty, true);
    });
    test('歌词匹配：返回对应歌曲歌词', () {
      final l = LyricMatcher.match(SongLibrary.all[0]);
      expect(l.isNotEmpty, true);
    });
    test('歌词高亮：随时间轴推进', () {
      final l = LyricMatcher.match(SongLibrary.all[0]);
      expect(LyricMatcher.activeIndex(l, Duration.zero), 0);
      expect(LyricMatcher.activeIndex(l, const Duration(seconds: 15)), greaterThan(0));
      expect(LyricMatcher.activeIndex(l, const Duration(seconds: 45)), greaterThan(3));
    });
    test('音频源：每首歌都有合法URL', () {
      for (final s in SongLibrary.all) {
        expect(s.audioUrl.isNotEmpty, true);
        expect(s.audioUrl.startsWith('https://'), true);
      }
    });
  });
}
