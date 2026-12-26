import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class AddSongsSheet extends StatefulWidget {
  final LibraryService libraryService;
  final Set<String> existingTrackIds;

  const AddSongsSheet({
    super.key,
    required this.libraryService,
    required this.existingTrackIds,
  });

  static Future<List<Track>?> show(
    BuildContext context, {
    required LibraryService libraryService,
    required Set<String> existingTrackIds,
  }) {
    return showModalBottomSheet<List<Track>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddSongsSheet(
        libraryService: libraryService,
        existingTrackIds: existingTrackIds,
      ),
    );
  }

  @override
  State<AddSongsSheet> createState() => _AddSongsSheetState();
}

class _AddSongsSheetState extends State<AddSongsSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, Track> _selectedTracks = {};
  late List<Track> _results;

  @override
  void initState() {
    super.initState();
    _results = widget.libraryService.tracks;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _results = widget.libraryService.searchTracks(query);
    });
  }

  void _toggleTrack(Track track) {
    if (widget.existingTrackIds.contains(track.id)) return;
    setState(() {
      if (_selectedTracks.containsKey(track.id)) {
        _selectedTracks.remove(track.id);
      } else {
        _selectedTracks[track.id] = track;
      }
    });
  }

  void _submit() {
    if (_selectedTracks.isEmpty) return;
    Navigator.of(context).pop(_selectedTracks.values.toList());
  }

  Widget _buildCover(Track track) {
    final fallback = Container(
      color: AppColors.rose,
      child: const Center(
        child: Icon(Icons.music_note, size: 22, color: AppColors.accent),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 44,
        height: 44,
        child: track.coverAsset != null
            ? Image.asset(
                track.coverAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }

  Widget _buildTrackTile(ThemeData theme, Track track) {
    final bool alreadyAdded = widget.existingTrackIds.contains(track.id);
    final bool isSelected = _selectedTracks.containsKey(track.id);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: alreadyAdded ? null : () => _toggleTrack(track),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blush : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildCover(track),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: alreadyAdded
                          ? AppColors.muted
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.artistName ?? 'Unknown Artist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (alreadyAdded)
              Text(
                'Added',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                ),
              )
            else if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.accent,
                size: 24,
              )
            else
              const Icon(
                Icons.add_circle_outline,
                color: AppColors.muted,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final int selectedCount = _selectedTracks.length;
    final String buttonLabel = selectedCount == 0
        ? 'Select songs to add'
        : selectedCount == 1
            ? 'Add 1 song'
            : 'Add $selectedCount songs';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox(width: 4),
                  Text('Add songs', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: theme.colorScheme.onSurface,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search songs or artists',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _results.isEmpty
                    ? Center(
                        child: Text(
                          'No songs found',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) =>
                            _buildTrackTile(theme, _results[index]),
                      ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    disabledBackgroundColor:
                        AppColors.pink.withValues(alpha: 0.45),
                    disabledForegroundColor:
                        AppColors.ink.withValues(alpha: 0.45),
                  ),
                  onPressed: selectedCount > 0 ? _submit : null,
                  child: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
