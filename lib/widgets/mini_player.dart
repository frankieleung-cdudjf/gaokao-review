import 'package:flutter/material.dart';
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
        height: 52,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F1F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: ps.current.coverColor, borderRadius: BorderRadius.circular(9)),
              child: Center(child: Text(ps.current.emoji, style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ps.current.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(ps.current.artist, style: const TextStyle(fontSize: 10, color: AppColors.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            IconButton(
              icon: Icon(ps.playing ? Icons.pause : Icons.play_arrow, color: AppColors.textDark, size: 26),
              onPressed: ps.onTogglePlay,
            ),
            IconButton(
              icon: const Icon(Icons.list, color: AppColors.textDark, size: 22),
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}
