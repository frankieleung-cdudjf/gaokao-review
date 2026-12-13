import 'package:flutter/material.dart';
import '../main.dart';
import '../data.dart';
import '../services/audio_service.dart';
import 'liquid_glass.dart';

class MiniPlayer extends StatelessWidget {
  final VoidCallback onTap;
  const MiniPlayer({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final song = audioService.current;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: LiquidGlass(
          borderRadius: BorderRadius.circular(16),
          opacity: 0.55,
          tint: Colors.white,
          blur: 18,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Hero(
                tag: 'player_cover',
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: song.coverColor, borderRadius: BorderRadius.circular(9)),
                  child: Center(child: Text(song.emoji, style: const TextStyle(fontSize: 20))),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(song.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(song.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous, color: AppColors.textDark, size: 26),
                onPressed: () => audioService.previous(),
              ),
              IconButton(
                icon: Icon(audioService.isPlaying ? Icons.pause : Icons.play_arrow, color: AppColors.textDark, size: 28),
                onPressed: () => audioService.togglePlay(),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, color: AppColors.textDark, size: 26),
                onPressed: () => audioService.next(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
