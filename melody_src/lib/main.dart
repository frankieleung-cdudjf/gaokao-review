import 'package:flutter/material.dart';
import 'data.dart';
import 'pages/home_page.dart';
import 'pages/explore_page.dart';
import 'pages/mine_page.dart';
import 'widgets/mini_player.dart';
import 'pages/player_page.dart';
import 'pages/settings_sheet.dart';

void main() => runApp(const MelodyApp());

class AppColors {
  static const red = Color(0xFFE8443F);
  static const redSoft = Color(0xFFFFE9E7);
  static const pink = Color(0xFFFFD9D6);
  static const bg = Color(0xFFF7F7F9);
  static const textDark = Color(0xFF1C1C1E);
  static const textGrey = Color(0xFF9A9AA2);
  static const card = Colors.white;
}

class MelodyApp extends StatelessWidget {
  const MelodyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '旋律 · 音乐聚合',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.red,
        scaffoldBackgroundColor: AppColors.bg,
        fontFamily: '.SF Pro Display',
        splashFactory: NoSplash.splashFactory,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const MainShell(),
    );
  }
}

/// 播放状态（跨页面共享）
class PlayerState extends InheritedWidget {
  final Song current;
  final bool playing;
  final VoidCallback onTogglePlay;
  final Function(Song) onPlaySong;

  const PlayerState({
    Key? key,
    required this.current,
    required this.playing,
    required this.onTogglePlay,
    required this.onPlaySong,
    required Widget child,
  }) : super(key: key, child: child);

  static PlayerState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PlayerState>()!;
  }

  @override
  bool updateShouldNotify(PlayerState old) => current != old.current || playing != old.playing;
}

class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  Song _current = SongLibrary.all.first;
  bool _playing = false;

  void _openPlayer() {
    Navigator.of(context).push(
      PageRouteBuilder(
        fullscreenDialog: true,
        transitionsBuilder: (_, anim, __, child) =>
            SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(anim), child: child),
        pageBuilder: (_, __, ___) => const PlayerPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlayerState(
      current: _current,
      playing: _playing,
      onTogglePlay: () => setState(() => _playing = !_playing),
      onPlaySong: (song) => setState(() {
        _current = song;
        _playing = true;
      }),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: IndexedStack(
          index: _tab,
          children: [
            HomePage(onOpenPlayer: _openPlayer),
            ExplorePage(onOpenPlayer: _openPlayer),
            MinePage(onOpenSettings: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const SettingsSheet(),
              );
            }),
          ],
        ),
        bottomNavigationBar: _buildBottom(),
      ),
    );
  }

  Widget _buildBottom() {
    final tabs = [
      _TabDef(Icons.home_rounded, '首页'),
      _TabDef(Icons.explore_outlined, '探索'),
      _TabDef(Icons.account_circle_outlined, '我的'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(onTap: _openPlayer),
          SafeArea(
            top: false,
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(tabs.length, (i) {
                  final active = i == _tab;
                  return GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(tabs[i].icon, size: 24, color: active ? AppColors.red : AppColors.textGrey),
                        const SizedBox(height: 2),
                        Text(tabs[i].label, style: TextStyle(fontSize: 10, color: active ? AppColors.red : AppColors.textGrey)),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabDef {
  final IconData icon;
  final String label;
  const _TabDef(this.icon, this.label);
}
