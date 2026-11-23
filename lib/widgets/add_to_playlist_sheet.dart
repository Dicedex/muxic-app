import 'package:flutter/material.dart';
import '../main.dart';
import '../screens/playlist_detail_screen.dart';
import '../state/dunda_state_controller.dart';
import 'library_toggle_button.dart';

/// Opens a reusable bottom sheet to add a track to any existing or newly
/// created playlist, persisting via [DundaStateController].
void showAddToPlaylistSheet(
  BuildContext context, {
  required String title,
  required String artist,
  String albumTitle = 'Single Release',
  String duration = '03:30',
  String imageUrl = '',
}) {
  final safeImageUrl = imageUrl.isNotEmpty
      ? imageUrl
      : DundaStateController.instance.currentTrack.artworkUrl;
  final songEntry = DundaPlaylistSongEntry(
    id: 'pl_song_${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}',
    title: title,
    artist: artist,
    albumTitle: albumTitle,
    duration: duration,
    imageUrl: safeImageUrl,
  );

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: DundaPalette.of(context).card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return _AddToPlaylistSheetBody(
        parentContext: context,
        songEntry: songEntry,
      );
    },
  );
}

class _AddToPlaylistSheetBody extends StatefulWidget {
  final BuildContext parentContext;
  final DundaPlaylistSongEntry songEntry;

  const _AddToPlaylistSheetBody({
    required this.parentContext,
    required this.songEntry,
  });

  @override
  State<_AddToPlaylistSheetBody> createState() =>
      _AddToPlaylistSheetBodyState();
}

class _AddToPlaylistSheetBodyState extends State<_AddToPlaylistSheetBody> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _nameController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  List<_PlaylistOption> _buildOptions() {
    final options = <_PlaylistOption>[];
    for (final custom in _appState.customPlaylists) {
      final resolved = _appState.resolvePlaylistTracks(custom.id, const []);
      options.add(
        _PlaylistOption(
          id: custom.id,
          title: custom.title,
          subtitle: '${resolved.length} tracks • Created by You',
          imageUrl: custom.imageUrl,
          baseDefaults: const [],
        ),
      );
    }
    for (final catalogItem in DundaPlaylistData.catalog) {
      final defaults = catalogItem.tracks
          .map(
            (t) => DundaPlaylistSongEntry(
              id: t.id,
              title: t.title,
              artist: t.artist,
              albumTitle: t.albumTitle,
              duration: t.duration,
              imageUrl: t.imageUrl,
            ),
          )
          .toList();
      final resolved = _appState.resolvePlaylistTracks(catalogItem.id, defaults);
      options.add(
        _PlaylistOption(
          id: catalogItem.id,
          title: catalogItem.title,
          subtitle: '${resolved.length} tracks • ${catalogItem.creatorName}',
          imageUrl: catalogItem.imageUrl,
          baseDefaults: defaults,
        ),
      );
    }
    return options;
  }

  void _selectPlaylist(_PlaylistOption option) {
    _appState.addTrackToPlaylist(
      playlistId: option.id,
      track: widget.songEntry,
      baseDefaults: option.baseDefaults,
    );
    Navigator.of(context).pop();
    showDundaToast(
      widget.parentContext,
      'Added "${widget.songEntry.title}" to "${option.title}"',
    );
  }

  void _createAndAdd() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final created = _appState.createCustomPlaylist(
      title: name,
      imageUrl: widget.songEntry.imageUrl,
      initialTracks: [widget.songEntry],
    );
    Navigator.of(context).pop();
    showDundaToast(
      widget.parentContext,
      'Created "${created.title}" & added "${widget.songEntry.title}"',
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _buildOptions();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceDim,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add to Playlist',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${widget.songEntry.title} • ${widget.songEntry.artist}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!_isCreating)
              PressableScaleButton(
                key: const Key('add_to_playlist_create_toggle'),
                pressedScale: 0.98,
                onTap: () => setState(() => _isCreating = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_circle_rounded,
                        color: DundaColors.secondary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Create New Playlist & Add',
                        style: DundaTypography.titleSm(
                          color: DundaColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DundaColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: DundaColors.secondary.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const Key('new_playlist_inline_field'),
                      controller: _nameController,
                      autofocus: true,
                      style: DundaTypography.bodyMd(color: DundaColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Playlist title...',
                        hintStyle: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: DundaColors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _isCreating = false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PressableScaleButton(
                            key: const Key('confirm_create_and_add_button'),
                            pressedScale: 0.96,
                            onTap: _createAndAdd,
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: DundaColors.secondary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Create & Add',
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: DundaColors.surfaceDim.withValues(alpha: 0.8),
                ),
                itemBuilder: (_, idx) {
                  final opt = options[idx];
                  return InkWell(
                    key: Key('pick_playlist_${opt.id}'),
                    onTap: () => _selectPlaylist(opt),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Image.network(
                                opt.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: DundaColors.primaryContainer,
                                  child: const Icon(
                                    Icons.queue_music_rounded,
                                    color: DundaColors.secondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opt.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  opt.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.add_rounded,
                            color: DundaColors.secondary,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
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

class _PlaylistOption {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final List<DundaPlaylistSongEntry> baseDefaults;

  const _PlaylistOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.baseDefaults,
  });
}
