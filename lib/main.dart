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

/// Apple Music 风格配色（深色 + 毛玻璃 + 红强调）
class AppColors {
  static const red = Color(0xFFFA243C);
  static const redSoft = Color(0x33FA243C);
  static const pink = Color(0x33FA243C);
  static const bg = Color(0xFF000000);
  static const surface = Color(0xFF1C1C1E);
  static const surface2 = Color(0xFF2C2C2E);
  static const textDark = Colors.white;
  static const textGrey = Color(0xFF8E8E93);
  static const card = Color(0xFF1C1C1E);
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
        brightness: Brightness.dark,
        primaryColor: AppColors.red,
        scaffoldBackgroundColor: AppColors.bg,
        canvasColor: AppColors.bg,
        fontFamily: '.SF Pro Display',
        splashFactory: NoSplash.splashFactory,
        cardColor: AppColors.surface,
        dividerColor: AppColors.surface2,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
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
      decoration: const BoxDecoration(color: Color(0xFF121212)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(onTap: _openPlayer),
          SafeArea(
            top: false,
            child: SizedBox(
              height: 58,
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
                        Icon(tabs[i].icon, size: 25,
                          color: active ? AppColors.red : AppColors.textGrey),
                        const SizedBox(height: 2),
                        Text(tabs[i].label, style: TextStyle(
                          fontSize: 10,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                          color: active ? AppColors.red : AppColors.textGrey)),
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
