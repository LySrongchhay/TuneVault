import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

const double _coverSize = 112;
const double _carouselHeight = 162;
const double _horizontalPadding = 20;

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
  late final List<Track> _mixTracks;

  @override
  void initState() {
    super.initState();
    _mixTracks = widget.discoverService
        .generateDiscoverMix(playlistId: 'discover-mix')
        .tracks;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.rose.withValues(alpha: 0.8),
            AppColors.blush.withValues(alpha: 0.7),
            AppColors.white,
          ],
          stops: const [0.0, 0.16, 0.34],
        ),
      ),
      child: SafeArea(
        // Only pad the top so the gradient bleeds behind the status bar;
        // HomeShell handles bottom safe-area spacing.
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DiscoverHeader(),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.playback,
                builder: (context, _) {
                  final recentTracks =
                      widget.discoverService.getUniqueRecentTracks();
                  final libraryTracks = widget.discoverService.library.tracks;
                  final activeId = widget.playback.currentTrack?.id;

                  return ListView(
                    padding: const EdgeInsets.only(bottom: 20),
                    children: [
                      _DiscoverSection(
                        title: 'Recently played',
                        tracks: recentTracks,
                        activeId: activeId,
                        emptyText:
                            'Play a few songs from your Library to see them here.',
                        onTrackTap: (index) => widget.playback
                            .playQueue(recentTracks, startIndex: index),
                      ),
                      _DiscoverSection(
                        title: 'Discover mix',
                        tracks: _mixTracks,
                        activeId: activeId,
                        emptyText: 'No songs in your library yet.',
                        onTrackTap: (index) => widget.playback
                            .playQueue(_mixTracks, startIndex: index),
                      ),
                      _DiscoverSection(
                        title: 'From your library',
                        tracks: libraryTracks,
                        activeId: activeId,
                        emptyText: 'No songs in your library yet.',
                        onTrackTap: (index) => widget.playback
                            .playQueue(libraryTracks, startIndex: index),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverHeader extends StatelessWidget {
  const _DiscoverHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _horizontalPadding,
        12,
        _horizontalPadding,
        16,
      ),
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
}

class _DiscoverSection extends StatelessWidget {
  final String title;
  final List<Track> tracks;
  final String? activeId;
  final String emptyText;
  final ValueChanged<int> onTrackTap;

  const _DiscoverSection({
    required this.title,
    required this.tracks,
    required this.activeId,
    required this.onTrackTap,
    this.emptyText = 'No songs yet.',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            _horizontalPadding,
            4,
            _horizontalPadding,
            10,
          ),
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        if (tracks.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _horizontalPadding,
              0,
              _horizontalPadding,
              16,
            ),
            child: Text(emptyText, style: theme.textTheme.bodySmall),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
            child: SizedBox(
              height: _carouselHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tracks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return _SongCard(
                    track: track,
                    isActive: track.id == activeId,
                    onTap: () => onTrackTap(index),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _SongCard extends StatelessWidget {
  final Track track;
  final bool isActive;
  final VoidCallback onTap;

  const _SongCard({
    required this.track,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: _coverSize,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: track.coverAsset != null
                  ? Image.asset(
                      track.coverAsset!,
                      width: _coverSize,
                      height: _coverSize,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _FallbackCover(),
                    )
                  : const _FallbackCover(),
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
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _coverSize,
      height: _coverSize,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, size: 32, color: AppColors.accent),
    );
  }
}
