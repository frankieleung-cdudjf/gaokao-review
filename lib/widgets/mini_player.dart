import 'package:flutter/material.dart';
import 'dart:ui';
import '../main.dart';
import '../data.dart';

class MiniPlayer extends StatelessWidget {
  final VoidCallback onTap;
  const MiniPlayer({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ps = PlayerState.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2E).withOpacity(0.75),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Stack(
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(color: ps.current.coverColor, borderRadius: BorderRadius.circular(9)),
                      child: Center(child: Text(ps.current.emoji, style: const TextStyle(fontSize: 20))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ps.current.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(ps.current.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(ps.playing ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 26),
                      onPressed: ps.onTogglePlay,
                    ),
                    IconButton(
                      icon: const Icon(Icons.list, color: Colors.white, size: 22),
                      onPressed: onTap,
                    ),
                  ],
                ),
                // 底部真实播放进度条
                Positioned(
                  left: 0, right: 0, bottom: 0,
                  child: StreamBuilder<Duration>(
                    stream: ps.audio.positionStream,
                    builder: (context, snap) {
                      final pos = snap.data ?? Duration.zero;
                      final dur = ps.audio.duration ?? const Duration(seconds: 300);
                      final p = dur.inMilliseconds > 0 ? pos.inMilliseconds / dur.inMilliseconds : 0.0;
                      return LinearProgressIndicator(
                        value: p.clamp(0.0, 1.0),
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.red),
                        minHeight: 2,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
