import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class DiscoverScreen extends StatefulWidget {
  final DiscoverService discoverService;
  final PlaybackController playback;

  const DiscoverScreen({
    super.key,
    required this.discoverService,
    required this.playback,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late List<Track> _mixTracks;

  @override
  void initState() {
    super.initState();
    _mixTracks = widget.discoverService
        .generateDiscoverMix(playlistId: 'discover-mix')
        .tracks;
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Discover', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            'Rediscover music from your library',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackCover() {
    return Container(
      width: 112,
      height: 112,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, size: 32, color: AppColors.accent),
    );
  }

  Widget _buildSongCard(
    ThemeData theme,
    List<Track> tracks,
    int index,
    String? activeId,
  ) {
    final track = tracks[index];
    final bool isActive = track.id == activeId;

    return SizedBox(
      width: 112,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => widget.playback.playQueue(tracks, startIndex: index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: track.coverAsset != null
                  ? Image.asset(
                      track.coverAsset!,
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildFallbackCover(),
                    )
                  : _buildFallbackCover(),
            ),
            const SizedBox(height: 6),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isActive
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              track.artistName ?? 'Unknown Artist',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    ThemeData theme,
    String title,
    List<Track> tracks,
    String? activeId, {
    String? emptyText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        if (tracks.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(
              emptyText ?? 'No songs yet.',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 162,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tracks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return _buildSongCard(theme, tracks, index, activeId);
                },
              ),
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.playback,
      builder: (context, _) {
        final recentTracks = widget.discoverService.getUniqueRecentTracks();
        final mixTracks = _mixTracks;
        final libraryTracks = widget.discoverService.library.tracks;
        final String? activeId = widget.playback.currentTrack?.id;

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [
                AppColors.blush,
                AppColors.white,
              ],
            ),
          ),
          child: SafeArea(
            // Only pad the top so the gradient bleeds behind the status bar;
            // HomeShell handles bottom safe-area spacing.
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                _buildHeader(theme),
                _buildSection(
                  theme,
                  'Recently played',
                  recentTracks,
                  activeId,
                  emptyText:
                      'Play a few songs from your Library to see them here.',
                ),
                _buildSection(
                  theme,
                  'Discover mix',
                  mixTracks,
                  activeId,
                  emptyText: 'No songs in your library yet.',
                ),
                _buildSection(
                  theme,
                  'From your library',
                  libraryTracks,
                  activeId,
                  emptyText: 'No songs in your library yet.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
