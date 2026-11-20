import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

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
      backgroundColor: DundaColors.surface,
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
              color: DundaColors.primary,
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

  Widget _buildSongRow(_SongVaultItem song) {
    final isCurrent = _activeSongId == song.id;
    final isPlayingCurrent = isCurrent && _appState.isPlaying;

    return InkWell(
      onTap: () => _playSong(song, openPlayer: true),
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
              pressedScale: 0.90,
              onTap: () => _playSong(song, openPlayer: true),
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
    );
  }

  Widget _buildDockedMiniPlayer() {
    final active = _activeSong;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: PressableScaleButton(
        pressedScale: 0.985,
        onTap: () => Navigator.of(context).pushNamed('/player'),
        child: Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Progress Bar
              Container(
                height: 3,
                width: double.infinity,
                color: DundaColors.surfaceDim,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _appState.playbackProgress.clamp(0.05, 1.0),
                  child: Container(color: DundaColors.primaryContainer),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Image.network(
                          active.imageUrl,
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  active.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelMd(
                                    color: DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'OFFLINE',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 8.5),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${active.artist} • Zambian Hits Vol. 1',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PressableScaleButton(
                      pressedScale: 0.90,
                      onTap: () => _playAdjacent(-1),
                      child: const SizedBox(
                        width: 30,
                        height: 30,
                        child: Icon(
                          Icons.skip_previous_rounded,
                          size: 20,
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    PressableScaleButton(
                      pressedScale: 0.92,
                      onTap: _appState.togglePlayPause,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: DundaColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _appState.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: DundaColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    PressableScaleButton(
                      pressedScale: 0.90,
                      onTap: () => _playAdjacent(1),
                      child: const SizedBox(
                        width: 30,
                        height: 30,
                        child: Icon(
                          Icons.skip_next_rounded,
                          size: 20,
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.92),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SongsBottomNavTab(
                  icon: Icons.radio_outlined,
                  label: 'Home',
                  isActive: false,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/home'),
                ),
                _SongsBottomNavTab(
                  icon: Icons.travel_explore_rounded,
                  label: 'Explore',
                  isActive: false,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/explore'),
                ),
                _SongsBottomNavTab(
                  icon: Icons.waves_rounded,
                  label: 'Library',
                  isActive: true,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/library'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SongsBottomNavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SongsBottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? DundaColors.secondary
        : DundaColors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? DundaColors.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Icon(
                icon,
                size: 22,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: DundaTypography.labelSm(
                color: color,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
