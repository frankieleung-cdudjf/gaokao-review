import 'package:flutter/material.dart';
import 'data.dart';
import 'services/audio_service.dart';
import 'pages/home_page.dart';
import 'pages/explore_page.dart';
import 'pages/mine_page.dart';
import 'widgets/mini_player.dart';
import 'pages/player_page.dart';
import 'pages/settings_sheet.dart';

void main() => runApp(const MelodyApp());

/// 参考截图配色（浅色 + 粉色强调 + 柔和渐变）
class AppColors {
  static const red = Color(0xFFF52549);
  static const redSoft = Color(0xFFFFE1E6);
  static const pink = Color(0xFFFFE1E6);
  static const bg = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF5F5F7);
  static const surface2 = Color(0xFFEEEFF3);
  static const textDark = Color(0xFF1C1C1E);
  static const textGrey = Color(0xFF9A9AA2);
  static const card = Color(0xFFFFFFFF);
}

/// 全局单例播放服务
final AudioService audioService = AudioService();

class MelodyApp extends StatelessWidget {
  const MelodyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '旋律 · 音乐聚合',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.red,
        scaffoldBackgroundColor: AppColors.bg,
        canvasColor: AppColors.bg,
        fontFamily: '.SF Pro Display',
        splashFactory: NoSplash.splashFactory,
        cardColor: AppColors.card,
        dividerColor: AppColors.surface2,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textDark),
          titleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const MainShell(),
    );
  }
}

/// 播放状态（跨页面共享）—— 全部委托给真实 AudioService
class PlayerState extends InheritedWidget {
  final Song current;
  final bool playing;
  final AudioService audio;
  final VoidCallback onTogglePlay;
  final Function(Song) onPlaySong;
  final Function(List<Song>, int) onPlayQueue;

  const PlayerState({
    Key? key,
    required this.current,
    required this.playing,
    required this.audio,
    required this.onTogglePlay,
    required this.onPlaySong,
    required this.onPlayQueue,
    required Widget child,
  }) : super(key: key, child: child);

  static PlayerState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PlayerState>()!;
  }

  @override
  bool updateShouldNotify(PlayerState old) =>
      current != old.current || playing != old.playing;
}

class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // 播放状态/切歌时刷新继承树
    audioService.addListener(_onAudioChanged);
  }

  void _onAudioChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    audioService.removeListener(_onAudioChanged);
    super.dispose();
  }

  void _openPlayer() {
    Navigator.of(context).push(
      PageRouteBuilder(
        fullscreenDialog: true,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
        pageBuilder: (_, __, ___) => const PlayerPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlayerState(
      current: audioService.current,
      playing: audioService.isPlaying,
      audio: audioService,
      onTogglePlay: () => audioService.togglePlay(),
      onPlaySong: (song) => audioService.playSong(song),
      onPlayQueue: (songs, index) => audioService.playQueue(songs, index),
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
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(onTap: _openPlayer),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(tabs.length, (i) {
                    final active = i == _tab;
                    final isCenter = i == 1;
                    if (isCenter) {
                      // 中间红色圆形指南针按钮
                      return GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 34, height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.red,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: AppColors.red.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 3))],
                              ),
                              child: const Icon(Icons.explore, color: Colors.white, size: 20),
                            ),
                            const SizedBox(height: 3),
                            Text('探索', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.red)),
                          ],
                        ),
                      );
                    }
                    return GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tabs[i].icon, size: 24,
                            color: active ? AppColors.textDark : AppColors.textGrey),
                          const SizedBox(height: 3),
                          Text(tabs[i].label, style: TextStyle(
                            fontSize: 10,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                            color: active ? AppColors.textDark : AppColors.textGrey)),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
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
