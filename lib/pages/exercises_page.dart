import 'package:flutter/material.dart';
import '../main.dart';

class ExercisesPage extends StatefulWidget {
  const ExercisesPage({Key? key}) : super(key: key);

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  String _filter = '全部';

  static const List<_Question> _questions = [
    _Question('物理', '关于矢量与标量的说法，下列正确的是？', '力学 · 矢量', '中等'),
    _Question('数学', '已知函数 f(x)=x²-2x，求 f(x) 的最小值。', '函数 · 二次函数', '基础'),
    _Question('化学', '下列物质中属于电解质的是？', 'chemical · 物质分类', '基础'),
    _Question('生物', '细胞有丝分裂过程中，DNA 复制发生在？', '细胞 · 分裂', '中等'),
    _Question('物理', '带电粒子在匀强磁场中的运动轨迹分析。', '电磁学 · 洛伦兹力', '较难'),
    _Question('数学', '求数列 {aₙ} 的通项公式，其中 a₁=1，aₙ₊₁=2aₙ+1。', '数列 · 递推', '中等'),
  ];

  List<_Question> get _visible {
    if (_filter == '全部') return _questions;
    return _questions.where((q) => q.subject == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(title: '习题库', subtitle: '按科目刷题 · 巩固每一个考点'),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: ['全部', '物理', '数学', '化学', '生物'].length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final label = ['全部', '物理', '数学', '化学', '生物'][i];
                  final active = label == _filter;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: active ? null : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Center(child: Text(label, style: TextStyle(fontSize: 13, color: active ? Colors.white : AppTheme.textGrey, fontWeight: active ? FontWeight.w600 : FontWeight.normal))),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: _visible.map((q) => _buildQuestion(q)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(_Question q) {
    Color tagColor;
    switch (q.subject) {
      case '物理': tagColor = AppTheme.primary; break;
      case '数学': tagColor = const Color(0xFF8B7CF6); break;
      case '化学': tagColor = const Color(0xFF34B79A); break;
      default: tagColor = const Color(0xFFF5845A);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('打开「${q.subject}」题目练习'),
                duration: const Duration(seconds: 2)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: tagColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text(q.subject, style: TextStyle(fontSize: 11, color: tagColor, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Text(q.point, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                const Spacer(),
                Text(q.level, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
              ],
            ),
            const SizedBox(height: 10),
            Text(q.title, style: const TextStyle(fontSize: 14, color: AppTheme.textDark, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _Question {
  final String subject;
  final String title;
  final String point;
  final String level;
  const _Question(this.subject, this.title, this.point, this.level);
}
