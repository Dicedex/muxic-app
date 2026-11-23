import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/library_toggle_button.dart';
import '../widgets/swipeable_song_row.dart';
import 'album_detail_screen.dart';

class _SongVaultItem {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final String genre;
  final String imageUrl;

  const _SongVaultItem({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.genre,
    required this.imageUrl,
  });
}

/// Library Sub-Screen: All Songs (matched to Dunda light theme & elevation)
class DundaLibrarySongsScreen extends StatefulWidget {
  const DundaLibrarySongsScreen({super.key});

  @override
  State<DundaLibrarySongsScreen> createState() =>
      _DundaLibrarySongsScreenState();
}

class _DundaLibrarySongsScreenState extends State<DundaLibrarySongsScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';
  String _selectedGenre = 'All';
  int _sortModeIndex = 0; // 0: Date Added, 1: Title A-Z, 2: Artist
  String _activeSongId = 'aweah';

  static const List<String> _genres = [
    'All',
    'Zed Beats',
    'Amapiano',
    'Hip-Hop',
    'Gospel',
    'Afro-Pop',
  ];

  static const List<String> _sortLabels = [
    'Date Added',
    'Title (A–Z)',
    'Artist',
  ];

  static const List<_SongVaultItem> _songs = [
    _SongVaultItem(
      id: 'aweah',
      title: 'Aweah',
      artist: 'Yo Maps',
      duration: '3:24',
      genre: 'Afro-Pop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDUTLNsoJyl2H22CTfOxNjQDwWwFl5Z7JqF0OAVnTr2VQg-8_Rm0ev5JfjFF0heONMOxc45A_-NQrT7zqAsCPRBsTa6cOuF4FlmCtRRxuyHl29HeEsz1s0s-q0a9WzVjP0zzxBTSlJ7KVYIQiIh2ReWryeQoU2B106sjN9pjczGAUfkTsZ0-SlblOVq1C951jLHEiJP4fvAFCuuECwyNUrVi3fWBjUKlWbIiQTBpOE',
    ),
    _SongVaultItem(
      id: 'ku_wire',
      title: 'Ku Wire',
      artist: 'Slapdee ft. 408 Empire',
      duration: '3:48',
      genre: 'Hip-Hop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC9vhe_xY6T7KXWLJvr7BQxH3gYbhOuAa_daP2WUk4ihRQsnU5jldhk4zIajvMPWEyicDso801Fg1OHTGSoyId9y_ZprnxhBxrUeBm3XjoCkRIlBRTvT9C-_aNlBDPHBGl8sM49TKpsVfaO1EfjU7wfHiT0KtefAq7jr5wGgDwLHvJvChw7ag3mGnbP2qmaGOc1dRvuO9cDvgHNJ5XaG-rT8eNsJYv_2KZSuwAkmpk',
    ),
    _SongVaultItem(
      id: 'so_che',
      title: 'So Che',
      artist: 'Macky 2',
      duration: '3:12',
      genre: 'Zed Beats',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDntsF6psF2BxLtfnbSfXaiTc4po1dEQjUy0Gz0Vl_xrn6bHRr87aLTl4GYrS9kdT8As33gHl44ftVb3Q7HAQX8802DwAAW9uwgOa6yPiITf24-e4nJ2HYL958QASXF_SoFAcFVG4xO94sBL1o7IfHDas6_RoQ4-kjJ0CfOqvSfOGN16F9OLsBRubvxCdmTogKyCGo83UJ_nqzTVZekJBL_FI-055WLoet-CuUR_XA',
    ),
    _SongVaultItem(
      id: 'teti_mpepule',
      title: 'Teti Mpepule',
      artist: 'Pompi & Mag44',
      duration: '4:05',
      genre: 'Gospel',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAq_ci2Fz23i9qO6FvBu4dXhRRt1GQMdT9KiOrKmwB9sgQYguvXZR2SEcb0c0YAaIbl9Ma3-Q6UyLvVwrxFbMzRPmOBAUfl5gSSd6x1_AXOCIb3ubSpCj4jXOqxeSpcZLlwPVVhCgNh49Nd8hh0cC_jFWq98qRfwvTwSIZWphA8urAcGIqO8NbIcXvutttjdpm-2r5jIMiwXicP_7QC5MRMahJqkj3jkhv7sjWsyeY',
    ),
    _SongVaultItem(
      id: 'mutima_wanga',
      title: 'Mutima Wanga',
      artist: 'Chef 187',
      duration: '3:35',
      genre: 'Hip-Hop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBejKZOu-Aup2Z_uzsWOlmbm5_mP1aJELLJNhGz7XC2IEGAOazFVDRuYHtUzVA2J7A8LnV0alYFJbLBcowpyYSblLFtpqVLCb3J9aJKvF3QP0ovpDT-Tt-i7vWLpv5rj6CQ8qOMMPE9Ma361byrluHsrkOOXgRPz1q8_8hhxQIXQu9DPD4TW-VFz__miGy_xRsiApnAGTX6e4NnP0qt4B3INXsDXtskqU0pkNZa4v0',
    ),
    _SongVaultItem(
      id: 'fuba',
      title: 'Fuba',
      artist: 'Cleo Ice Queen',
      duration: '2:56',
      genre: 'Amapiano',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBxOUZP_aqF3wQydaRYsNq6D15K_cGBzCFY3YOG5vPKS1l8eSH-diib9r8kbzr9KJ8Alrr2wkJfkLYMNMMQiR_9FodQIDurSVGVoV-VKg2UQK7FrqnbOHUGIp4fCQoNKVfeD0cU61EAuxVIDMn2AYmtEqH9SpLHu07lM7XmCyzqqclDGVVaPXHmsJNw4vyfbGvke67-G9vcWu0OI_m0S5qwo45gvZv1j-6eP3oe-Fg',
    ),
    _SongVaultItem(
      id: 'lover',
      title: 'Lover',
      artist: 'Towela Kaira',
      duration: '3:18',
      genre: 'Afro-Pop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAiiMwCtejRcCaCy_S9yRcPjrmZ9toWREQQ1hTJfA6QR5g-2VEemRyTCinfqKBwFvy2wxwY4lN3-AReB6-Ylb9tWB2RfhFMAZppGL6LCjzgIg92bqV_lbTdOkCNOPYmN_x7PtwwKNsLn53s8GW5sGSieGDFdw1SU-SSb2PKzZ-MkO9MvyFSHguQNcG5h9rYWnllrjwqa-zomFJbzXC1HuX3XkAJkkJdYzmdDlFWNEQ',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  List<_SongVaultItem> get _filteredSongs {
    final q = _searchQuery.trim().toLowerCase();
    final list = _songs.where((song) {
      final matchesGenre =
          _selectedGenre == 'All' || song.genre == _selectedGenre;
      final matchesQuery = q.isEmpty ||
          song.title.toLowerCase().contains(q) ||
          song.artist.toLowerCase().contains(q) ||
          song.genre.toLowerCase().contains(q);
      return matchesGenre && matchesQuery;
    }).toList();

    if (_sortModeIndex == 1) {
      list.sort((a, b) => a.title.compareTo(b.title));
    } else if (_sortModeIndex == 2) {
      list.sort((a, b) => a.artist.compareTo(b.artist));
    }
    return list;
  }

  _SongVaultItem get _activeSong {
    for (final s in _songs) {
      if (s.id == _activeSongId) return s;
    }
    return _songs.first;
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  void _playSong(_SongVaultItem song, {bool openPlayer = false}) {
    setState(() => _activeSongId = song.id);
    _appState.selectTrackByTitle(song.title);
    if (!_appState.isPlaying) {
      _appState.togglePlayPause();
    }
    if (openPlayer) {
      Navigator.of(context).pushNamed('/player');
    }
  }

  void _toggleSongPlayPause(_SongVaultItem song) {
    if (_activeSongId == song.id) {
      _appState.togglePlayPause();
    } else {
      _playSong(song);
    }
  }

  void _playAdjacent(int delta) {
    final idx = _songs.indexWhere((s) => s.id == _activeSongId);
    final nextIdx = ((idx < 0 ? 0 : idx) + delta + _songs.length) % _songs.length;
    _playSong(_songs[nextIdx]);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final songs = _filteredSongs;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 74,
                bottom: bottomPadding + 160,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSearchOpen) ...[
                      _buildSearchField(),
                      const SizedBox(height: 14),
                    ],

                    // Playback Actions: Shuffle All & Play All
                    _buildPlaybackActionsRow(songs),
                    const SizedBox(height: 14),

                    // Scrollable Genre & Category Filter Chips
                    _buildGenreFilterChips(),
                    const SizedBox(height: 14),

                    // Sort & Count Header
                    _buildSortAndCountRow(songs.length),
                    const SizedBox(height: 10),

                    // Streamlined Clean Songs List Card
                    _buildSongsListCard(songs),
                  ],
                ),
              ),
            ),
          ),

          // Sticky Centered Top Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPadding),
          ),

          // Persistent Mini-Player Docked Above Bottom Nav
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: _buildDockedMiniPlayer(),
          ),

          // Shared Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.94),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 62,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 84),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'All Songs',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '142 TRACKS • 8.4 HOURS',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: DundaColors.onSurface,
                            size: 24,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PressableScaleButton(
                            pressedScale: 0.92,
                            onTap: () {
                              setState(() {
                                _isSearchOpen = !_isSearchOpen;
                                if (!_isSearchOpen) {
                                  _searchController.clear();
                                  _searchQuery = '';
                                }
                              });
                            },
                            child: SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                _isSearchOpen
                                    ? Icons.close_rounded
                                    : Icons.search_rounded,
                                color: DundaColors.secondary,
                                size: 22,
                              ),
                            ),
                          ),
                          PressableScaleButton(
                            pressedScale: 0.92,
                            onTap: () =>
                                Navigator.of(context).pushNamed('/settings'),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.more_vert_rounded,
                                color: DundaColors.onSurface,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _cardShadow,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        decoration: InputDecoration(
          hintText: 'Search offline tracks or artists...',
          hintStyle: DundaTypography.bodyMd(
            color: DundaColors.onSurfaceVariant,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: DundaColors.secondary,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildPlaybackActionsRow(List<_SongVaultItem> songs) {
    final allDownloaded =
        _appState.areAllSongsDownloaded(songs.map((s) => s.title));

    return Row(
      children: [
        Expanded(
          child: PressableScaleButton(
            pressedScale: 0.97,
            onTap: () {
              if (!_appState.isShuffleEnabled) {
                _appState.toggleShuffle();
              }
              if (songs.isNotEmpty) {
                _playSong(songs.last, openPlayer: true);
              }
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shuffle_rounded,
                    size: 20,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Shuffle All (142)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: allDownloaded
              ? 'All songs downloaded offline'
              : 'Download list for offline listening',
          child: PressableScaleButton(
            key: const Key('songs_download_list_button'),
            pressedScale: 0.94,
            onTap: () {
              if (songs.isEmpty) return;
              final wasAll = allDownloaded;
              _appState.toggleDownloadAllSongs(songs.map((s) => s.title));
              showDundaToast(
                context,
                wasAll
                    ? 'Removed ${songs.length} songs from offline downloads'
                    : 'Downloaded ${songs.length} songs & added to Library',
              );
            },
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: allDownloaded
                    ? DundaColors.secondary
                    : DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _cardShadow,
              ),
              child: Icon(
                allDownloaded
                    ? Icons.download_done_rounded
                    : Icons.download_rounded,
                color: allDownloaded
                    ? DundaColors.primary
                    : DundaColors.secondary,
                size: 23,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        PressableScaleButton(
          pressedScale: 0.94,
          onTap: () {
            if (songs.isNotEmpty) {
              _playSong(songs.first, openPlayer: true);
            }
          },
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: DundaColors.secondary,
              borderRadius: BorderRadius.circular(14),
              boxShadow: _cardShadow,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: DundaColors.onPrimary,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenreFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (int i = 0; i < _genres.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () => setState(() => _selectedGenre = _genres[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _selectedGenre == _genres[i]
                      ? DundaColors.secondary
                      : DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: _cardShadow,
                ),
                child: Text(
                  _genres[i],
                  style: DundaTypography.labelMd(
                    color: _selectedGenre == _genres[i]
                        ? DundaColors.primary
                        : DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSortAndCountRow(int visibleCount) {
    final label = _selectedGenre == 'All'
        ? '142 songs'
        : '$visibleCount songs in $_selectedGenre';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        PressableScaleButton(
          pressedScale: 0.95,
          onTap: () => setState(
            () => _sortModeIndex = (_sortModeIndex + 1) % _sortLabels.length,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sort: ${_sortLabels[_sortModeIndex]}',
                style: DundaTypography.labelMd(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.expand_more_rounded,
                size: 16,
                color: DundaColors.secondary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSongsListCard(List<_SongVaultItem> songs) {
    if (songs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _cardShadow,
        ),
        child: Center(
          child: Text(
            'No songs match your filter.',
            style: DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < songs.length; i++) ...[
            _buildSongRow(songs[i]),
            if (i < songs.length - 1)
              Divider(
                height: 1,
                indent: 72,
                endIndent: 12,
                color: DundaColors.surfaceDim.withValues(alpha: 0.9),
              ),
          ],
        ],
      ),
    );
  }

  void _openSongRelease(_SongVaultItem song) {
    final release = DundaAlbumData.forRelease(
      title: song.title,
      artist: song.artist,
      imageUrl: song.imageUrl,
      duration: song.duration,
      genre: song.genre,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DundaAlbumDetailScreen(album: release),
      ),
    );
  }

  Widget _buildSongRow(_SongVaultItem song) {
    final isCurrent = _activeSongId == song.id;
    final isPlayingCurrent = isCurrent && _appState.isPlaying;

    return SwipeableSongRow(
      songKey: 'lib_${song.id}',
      songTitle: song.title,
      child: InkWell(
        onTap: () => _openSongRelease(song),
        child: Container(
        color: isCurrent
            ? DundaColors.primaryContainer.withValues(alpha: 0.16)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Image.network(
                  song.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: DundaColors.primaryContainer,
                    child: const Icon(
                      Icons.music_note_rounded,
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
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: isCurrent
                                ? DundaColors.secondary
                                : DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.volume_up_rounded,
                          size: 14,
                          color: DundaColors.secondary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: isCurrent
                          ? DundaColors.onSurface
                          : DundaColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    song.duration,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            DownloadOfflineIcon(
              isDownloaded: _appState.isSongDownloaded(song.title),
              onToggle: () {
                final wasDownloaded = _appState.isSongDownloaded(song.title);
                _appState.toggleDownloadSong(song.title);
                showDundaToast(
                  context,
                  wasDownloaded
                      ? 'Removed "${song.title}" from offline downloads'
                      : 'Downloaded "${song.title}" & saved to Library',
                );
              },
            ),
            const SizedBox(width: 4),
            PressableScaleButton(
              pressedScale: 0.90,
              onTap: () => _toggleSongPlayPause(song),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? DundaColors.secondary
                      : DundaColors.surfaceDim,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlayingCurrent
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 20,
                  color: isCurrent
                      ? DundaColors.primary
                      : DundaColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 4),
            PressableScaleButton(
              key: Key('song_menu_${song.id}'),
              pressedScale: 0.90,
              onTap: () => _openSongActionsSheet(song),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _openSongActionsSheet(_SongVaultItem song) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DundaColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        final isDownloaded = _appState.isSongDownloaded(song.title);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceDim,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.titleSm(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${song.artist} • ${song.genre}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.playlist_add_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: const Text('Add to Playlist'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    showAddToPlaylistSheet(
                      context,
                      title: song.title,
                      artist: song.artist,
                      duration: song.duration,
                      imageUrl: song.imageUrl,
                    );
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.queue_music_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: const Text('Add to Up Next Queue'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _appState.addToQueue(song.title);
                    showDundaToast(context, 'Added "${song.title}" to queue');
                  },
                ),
                ListTile(
                  dense: true,
                  leading: Icon(
                    isDownloaded
                        ? Icons.download_done_rounded
                        : Icons.download_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: Text(
                    isDownloaded ? 'Remove Offline Download' : 'Download Offline',
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _appState.toggleDownloadSong(song.title);
                    showDundaToast(
                      context,
                      isDownloaded
                          ? 'Removed "${song.title}" from offline downloads'
                          : 'Downloaded "${song.title}" & saved to Library',
                    );
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.album_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: const Text('Open Release Details'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _openSongRelease(song);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDockedMiniPlayer() {
    final active = _activeSong;
    return DundaMiniPlayer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      titleOverride: active.title,
      subtitleOverride: active.artist,
      artworkUrlOverride: active.imageUrl,
      onNext: () => _playAdjacent(1),
      onPrevious: () => _playAdjacent(-1),
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return DundaBottomNavBar(
      activeTab: 'library',
      bottomPadding: bottomPadding,
    );
  }
}
