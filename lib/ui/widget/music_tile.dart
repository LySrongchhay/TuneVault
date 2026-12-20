import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class SongTile extends StatelessWidget {
  final Track track;
  final bool isActive;
  final VoidCallback onTap;
  final Widget? trailing;

  const SongTile({
    super.key,
    required this.track,
    required this.onTap,
    this.isActive = false,
    this.trailing,
  });

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    final remSeconds = seconds % 60;
    return '$minutes:${remSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final durationText = _formatDuration(track.durationSec);

    return Material(
      color: isActive ? AppColors.blush : AppColors.white,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: track.coverAsset != null
              ? Image.asset(
                  track.coverAsset!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildFallbackCover(),
                )
              : _buildFallbackCover(),
        ),
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isActive ? AppColors.accent : AppColors.ink,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${track.artistName ?? 'Unknown Artist'}${durationText.isNotEmpty ? ' • $durationText' : ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        trailing: trailing ??
            (isActive
                ? const Icon(Icons.equalizer, color: AppColors.accent)
                : null),
      ),
    );
  }

  Widget _buildFallbackCover() {
    return Container(
      width: 48,
      height: 48,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, color: AppColors.accent),
    );
  }
}
