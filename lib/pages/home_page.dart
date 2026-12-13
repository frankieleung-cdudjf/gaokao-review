import 'package:flutter/material.dart';
import '../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 打卡状态（演示用，真机可接本地存储）
  bool _checkedIn = false;
  int _mastered = 0;

  final List<_Subject> _subjects = [
    _Subject('物理', 0, 868, Icons.bolt, const Color(0xFF5B7CFA), const Color(0xFFE8EDFF)),
    _Subject('数学', 1, 463, Icons.show_chart, const Color(0xFF8B7CF6), const Color(0xFFEFEAFF)),
    _Subject('化学', 0, 360, Icons.science, const Color(0xFF34B79A), const Color(0xFFE2F6EF)),
    _Subject('生物', 0, 503, Icons.eco, const Color(0xFFF5845A), const Color(0xFFFFEBE3)),
    _Subject('地理', 0, 309, Icons.public, const Color(0xFF9AA5B5), const Color(0xFFEEF1F5), comingSoon: true),
  ];

  void _onCheckIn() {
    setState(() {
      _checkedIn = !_checkedIn;
      _mastered = _checkedIn ? 10 : 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_checkedIn ? '打卡成功！今日目标 10 个考点' : '已取消打卡'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: '高中理科核心提分复习系统',
              subtitle: '新疆新高考 3+1+2 | 物理方向',
              trailing: Container(
                margin: const EdgeInsets.only(top: 2),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 20,
                  child: Icon(Icons.add, color: AppTheme.primary, size: 22),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.18,
                children: _subjects.map((s) => _buildSubjectCard(s)).toList(),
              ),
            ),
            const SizedBox(height: 26),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '今日学习',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildTodayCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectCard(_Subject s) {
    final double progress = s.total == 0 ? 0 : s.done / s.total;
    return GlassCard(
      onTap: () {
        if (s.comingSoon) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('地理模块即将上线，敬请期待'),
                duration: Duration(seconds: 2)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('进入「${s.name}」— 共 ${s.total} 个知识点'),
                duration: const Duration(seconds: 2)),
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: s.comingSoon ? const Color(0xFFEEF1F5) : s.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(s.icon, color: s.comingSoon ? const Color(0xFFB7BEC9) : s.color, size: 24),
          ),
          const SizedBox(height: 14),
          Text(s.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          const SizedBox(height: 4),
          Text(
            s.comingSoon ? '即将上线' : '已完成 ${s.done} / ${s.total} 个知识点',
            style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFEEF0F5),
              valueColor: AlwaysStoppedAnimation<Color>(s.comingSoon ? const Color(0xFFD8DDE6) : s.color),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayCard() {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '今日已掌握 $_mastered 个考点',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
              GestureDetector(
                onTap: _onCheckIn,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: _checkedIn ? AppTheme.primary : AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    _checkedIn ? '已打卡' : '打卡',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _checkedIn ? Colors.white : AppTheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _mastered / 10,
              backgroundColor: const Color(0xFFEEF0F5),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '今日目标 10 个 · 今日已打卡',
            style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
        ],
      ),
    );
  }
}

class _Subject {
  final String name;
  final int done;
  final int total;
  final IconData icon;
  final Color color;
  final Color bg;
  final bool comingSoon;
  const _Subject(this.name, this.done, this.total, this.icon, this.color, this.bg, {this.comingSoon = false});
}
