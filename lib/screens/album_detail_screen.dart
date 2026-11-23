import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/library_toggle_button.dart';
import '../widgets/swipeable_song_row.dart';

/// Represents a single song within an album tracklist.
class DundaAlbumTrack {
  final int trackNumber;
  final String id;
  final String title;
  final String artist;
  final String duration;
  final bool isExplicit;

  const DundaAlbumTrack({
    required this.trackNumber,
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    this.isExplicit = false,
  });
}

/// Full album model with tracklist and footnote metadata.
class DundaAlbumData {
  final String id;
  final String title;
  final String artist;
  final String year;
  final String releaseDate;
  final String genre;
  final String totalDuration;
  final String label;
  final String producerCredit;
  final String copyrightNotice;
  final String audioQualityNote;
  final String imageUrl;
  final List<DundaAlbumTrack> tracks;

  const DundaAlbumData({
    required this.id,
    required this.title,
    required this.artist,
    required this.year,
    required this.releaseDate,
    required this.genre,
    required this.totalDuration,
    required this.label,
    required this.producerCredit,
    required this.copyrightNotice,
    this.audioQualityNote = 'Hi-Fi & Data-Saver Ready',
    required this.imageUrl,
    required this.tracks,
  });

  int get trackCount => tracks.length;
  bool get isSingle => tracks.length == 1;

  /// Resolves a song or release card to its matching catalog album, or builds
  /// a Single release page when the song is a standalone single.
  static DundaAlbumData forRelease({
    required String title,
    required String artist,
    required String imageUrl,
    String? albumTitle,
    String? duration,
    String? genre,
  }) {
    final cleanTitle =
        title.replaceFirst(RegExp(r'^#\d+\s+'), '').trim();
    final cleanArtist = artist.split('•').first.trim();
    final normalizedTitle = cleanTitle.toLowerCase();
    final normalizedAlbum = albumTitle?.trim().toLowerCase();

    for (final album in catalog) {
      if (normalizedAlbum != null &&
          normalizedAlbum.isNotEmpty &&
          album.title.toLowerCase() == normalizedAlbum) {
        return album;
      }
      if (album.title.toLowerCase() == normalizedTitle) {
        return album;
      }
      for (final track in album.tracks) {
        final t = track.title.toLowerCase();
        if (t == normalizedTitle ||
            t.contains(normalizedTitle) ||
            normalizedTitle.contains(t)) {
          return album;
        }
      }
    }

    final slug = normalizedTitle
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final singleDuration = (duration != null && duration.trim().isNotEmpty)
        ? duration.trim()
        : '3:24';

    return DundaAlbumData(
      id: 'single_${slug.isEmpty ? 'release' : slug}',
      title: cleanTitle,
      artist: cleanArtist.isEmpty ? 'Dunda Artist' : cleanArtist,
      year: '2025',
      releaseDate: 'February 14, 2025',
      genre: (genre != null && genre.trim().isNotEmpty)
          ? genre.trim()
          : 'Afro-Pop • Single',
      totalDuration: singleDuration,
      label: 'Dunda Digital Release',
      producerCredit: 'Produced for Dunda Music',
      copyrightNotice:
          '© 2025 ${cleanArtist.isEmpty ? 'Dunda Music' : cleanArtist} • ℗ 2025 Dunda Digital Distribution.',
      imageUrl: imageUrl,
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'single_track_${slug.isEmpty ? '1' : slug}',
          title: cleanTitle,
          artist: cleanArtist.isEmpty ? 'Dunda Artist' : cleanArtist,
          duration: singleDuration,
        ),
      ],
    );
  }

  /// Default catalog of saved albums shared across Library and Album Detail.
  static const List<DundaAlbumData> catalog = [
    DundaAlbumData(
      id: 'try_again_deluxe',
      title: 'Try Again (Deluxe)',
      artist: 'Yo Maps',
      year: '2025',
      releaseDate: 'March 14, 2025',
      genre: 'Afro-Pop • Zed Beats',
      totalDuration: '47 min 18 sec',
      label: 'Olios Records / Kalandanya Music',
      producerCredit: 'Mr Stash, Maps Beats & C-Mark',
      copyrightNotice:
          '© 2025 Olios Records • ℗ 2025 Kalandanya Music Promotions. All rights reserved.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBKhbWAT3V-SxEd5-GkbUPrmXaQWMC5PxnYUC7WW2RzWEWASdu-eubP0iqdtZVDuYwFUANgnxVsFH0LvXFKSbQpAo6lvOxuz94pjTvvn35CBe57NnGJRTXy8UYJ0_qJwq8JF8LHUv2urtRIaoIei_REc3mDUvQEoQ8dUT9890Z6IRWV_1OlXJt4PgATmOEPSPP0jmGn1Nm0XGvUUWgEtXYN8sJFMklh9fGjhVrAhnM',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'ta_1',
          title: 'Aweah (Acoustic VIP)',
          artist: 'Yo Maps',
          duration: '3:42',
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'ta_2',
          title: 'Try Again',
          artist: 'Yo Maps ft. Abel Chungu',
          duration: '4:12',
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'ta_3',
          title: 'So Mone',
          artist: 'Yo Maps',
          duration: '3:28',
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'ta_4',
          title: 'Confirmation',
          artist: 'Yo Maps',
          duration: '3:36',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'ta_5',
          title: 'So Chabe',
          artist: 'Yo Maps',
          duration: '3:28',
        ),
        DundaAlbumTrack(
          trackNumber: 6,
          id: 'ta_6',
          title: 'Kondwa',
          artist: 'Yo Maps ft. Macky 2',
          duration: '3:51',
        ),
        DundaAlbumTrack(
          trackNumber: 7,
          id: 'ta_7',
          title: 'Finally',
          artist: 'Yo Maps',
          duration: '3:19',
        ),
        DundaAlbumTrack(
          trackNumber: 8,
          id: 'ta_8',
          title: 'Komando (Live Band Edit)',
          artist: 'Yo Maps',
          duration: '3:58',
        ),
      ],
    ),
    DundaAlbumData(
      id: 'amapiano_weekend_stash',
      title: 'Amapiano Weekend Stash',
      artist: 'Various Artists',
      year: '2025',
      releaseDate: 'January 24, 2025',
      genre: 'Amapiano • Afro-House',
      totalDuration: '52 min 40 sec',
      label: 'Dunda Curated Sessions',
      producerCredit: 'DJ Mzenga Man, KB & Lusaka Grooves',
      copyrightNotice:
          '© 2025 Dunda Music Vault • ℗ 2025 Southern Sound Collective.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAa_GmxGa-caVOJ0hKjETQFJgdcjHNPya4LrbsSm8vbr8xabrYRUKNLrq-6U3BdNSyBcrFClq-ZAxwuEG4C7TdPsDcu89LR95uVTXicReTksCcF6dCBJg9LFBOyyBXIJbYPvkpWl0S9tbTQbyRR3RKd-1oViJPsEULpr9ga4TQtYlnDwt26O72C7uFeKUEcSp6NkCm2N58SkPRfX1Kf52E1k1CO0A8OUgFzZ_l6S0U',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'ap_1',
          title: 'Fuba',
          artist: 'Cleo Ice Queen',
          duration: '2:56',
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'ap_2',
          title: 'Midnight Log Drum',
          artist: 'T-Sean & DJ Showstar',
          duration: '4:18',
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'ap_3',
          title: 'Cairo Road Bounce',
          artist: 'Chile One MrZambia',
          duration: '3:44',
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'ap_4',
          title: 'Weekend Groove (VIP)',
          artist: 'Towela Kaira ft. Jemax',
          duration: '3:52',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'ap_5',
          title: 'Kabulonga Sunset',
          artist: 'Chanda Na Kay',
          duration: '3:31',
        ),
        DundaAlbumTrack(
          trackNumber: 6,
          id: 'ap_6',
          title: 'After Hours Piano',
          artist: 'Mordecaii ZM',
          duration: '4:05',
        ),
      ],
    ),
    DundaAlbumData(
      id: 'sunday_soul_gospel',
      title: 'Sunday Soul & Gospel',
      artist: 'Abel Chungu & Friends',
      year: '2024',
      releaseDate: 'November 10, 2024',
      genre: 'Gospel • Afro-Soul',
      totalDuration: '44 min 09 sec',
      label: 'Lota House / Atmosphere Nation',
      producerCredit: 'Mag44 & Emmanuel Banda',
      copyrightNotice:
          '© 2024 Lota House Music • ℗ 2024 Atmosphere Nation Records.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC0y9MQCSR-W46A_wynoYHYY91JIoMfjqJJqWo-48N6Dwiilhvbl-a1Rnv761hC9lvqAfRc52p0v3lS11kiE3qvhUX83LS1UXaNag_lZ_268nyTjh0NfXKdENRriHG6qM6OD4XiwnhdOOctEfPyR4AEReyxIsWEaHXGlgT4vaL6Zl5o5I4IRtcTKY0FzYO6iiHPEWv_VaRHlAVbjNdS6HpfWn6QjZGfE7gYLt8llV8',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'sg_1',
          title: 'Teti Mpepule',
          artist: 'Pompi & Mag44',
          duration: '4:05',
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'sg_2',
          title: 'Blessings',
          artist: 'Pompi',
          duration: '3:54',
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'sg_3',
          title: 'Grace Over Everything',
          artist: 'Abel Chungu Musuka',
          duration: '4:22',
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'sg_4',
          title: 'Morning Praise (Acoustic)',
          artist: 'Esther Chungu',
          duration: '3:48',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'sg_5',
          title: 'Mulungu Alipo',
          artist: 'Abel Chungu & Pompi',
          duration: '4:31',
        ),
        DundaAlbumTrack(
          trackNumber: 6,
          id: 'sg_6',
          title: 'Peace in the Valley',
          artist: 'Mag44 ft. Chileshe Bwalya',
          duration: '4:15',
        ),
      ],
    ),
    DundaAlbumData(
      id: 'broke_nolunger',
      title: 'Broke Nolunger',
      artist: 'Chef 187',
      year: '2024',
      releaseDate: 'August 30, 2024',
      genre: 'Hip-Hop • Kopala Rap',
      totalDuration: '51 min 12 sec',
      label: 'Alpha Entertainments',
      producerCredit: 'Tonny Breezy, Mohsin Malik & Shinko Beats',
      copyrightNotice:
          '© 2024 Alpha Entertainments • ℗ 2024 Chef 187 Music. All rights reserved.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'bn_1',
          title: 'Petticoat',
          artist: 'Chef 187',
          duration: '3:58',
          isExplicit: true,
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'bn_2',
          title: 'Mutima Wanga',
          artist: 'Chef 187',
          duration: '3:35',
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'bn_3',
          title: 'Ba Yubu',
          artist: 'Chef 187',
          duration: '3:42',
          isExplicit: true,
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'bn_4',
          title: 'Broke Nolunger (Intro)',
          artist: 'Chef 187',
          duration: '2:49',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'bn_5',
          title: 'Kopala State of Mind',
          artist: 'Chef 187 ft. Macky 2',
          duration: '4:06',
          isExplicit: true,
        ),
        DundaAlbumTrack(
          trackNumber: 6,
          id: 'bn_6',
          title: 'Never Fold',
          artist: 'Chef 187 ft. Slapdee',
          duration: '3:51',
        ),
      ],
    ),
    DundaAlbumData(
      id: 'komando_live_sessions',
      title: 'Komando (Live Sessions)',
      artist: 'Yo Maps',
      year: '2024',
      releaseDate: 'June 7, 2024',
      genre: 'Afro-Soul • Live Band',
      totalDuration: '41 min 30 sec',
      label: 'Olios Records Live',
      producerCredit: 'Maps Beats & Lusaka Live Ensemble',
      copyrightNotice: '© 2024 Olios Records • ℗ 2024 Yo Maps Live Recordings.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'kl_1',
          title: 'Komando (Live Band Edit)',
          artist: 'Yo Maps',
          duration: '3:58',
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'kl_2',
          title: 'Aweah (Unplugged)',
          artist: 'Yo Maps',
          duration: '4:10',
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'kl_3',
          title: 'Pick It Up (Live)',
          artist: 'Yo Maps ft. Mic Burner',
          duration: '3:45',
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'kl_4',
          title: 'Kaleza (Acoustic)',
          artist: 'Yo Maps',
          duration: '3:32',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'kl_5',
          title: 'Nga Teimwe (Encore)',
          artist: 'Yo Maps',
          duration: '4:24',
        ),
      ],
    ),
    DundaAlbumData(
      id: 'street_chronicles',
      title: 'Street Chronicles',
      artist: 'Dizmo',
      year: '2025',
      releaseDate: 'February 14, 2025',
      genre: 'Hip-Hop • Zed Rap',
      totalDuration: '38 min 54 sec',
      label: 'Apa Ili So Entertainments',
      producerCredit: 'Miles, Eazy The Producer & Ricore',
      copyrightNotice:
          '© 2025 Apa Ili So Entertainments • ℗ 2025 Dizmo Official.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
      tracks: [
        DundaAlbumTrack(
          trackNumber: 1,
          id: 'sc_1',
          title: 'Fwedede',
          artist: 'Dizmo ft. Jae Cash',
          duration: '3:24',
          isExplicit: true,
        ),
        DundaAlbumTrack(
          trackNumber: 2,
          id: 'sc_2',
          title: 'Ku Wire',
          artist: 'Dizmo ft. Slapdee',
          duration: '3:48',
          isExplicit: true,
        ),
        DundaAlbumTrack(
          trackNumber: 3,
          id: 'sc_3',
          title: 'Street Gospel',
          artist: 'Dizmo',
          duration: '3:16',
        ),
        DundaAlbumTrack(
          trackNumber: 4,
          id: 'sc_4',
          title: 'Lusaka Nights',
          artist: 'Dizmo ft. Towela Kaira',
          duration: '3:41',
        ),
        DundaAlbumTrack(
          trackNumber: 5,
          id: 'sc_5',
          title: 'Ma Levels',
          artist: 'Dizmo',
          duration: '3:09',
          isExplicit: true,
        ),
      ],
    ),
  ];
}

/// Album Detail Screen displaying cover artwork at the top, playable song list,
/// and structured album credits/metadata in the footnote at the bottom.
class DundaAlbumDetailScreen extends StatefulWidget {
  final DundaAlbumData album;

  const DundaAlbumDetailScreen({
    super.key,
    required this.album,
  });

  @override
  State<DundaAlbumDetailScreen> createState() => _DundaAlbumDetailScreenState();
}

class _DundaAlbumDetailScreenState extends State<DundaAlbumDetailScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  String? _activeTrackId;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
    if (widget.album.tracks.isNotEmpty) {
      _activeTrackId = widget.album.tracks.first.id;
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];

  void _playTrack(DundaAlbumTrack track, {bool openPlayer = false}) {
    setState(() => _activeTrackId = track.id);
    _appState.selectTrackByTitle(track.title);
    if (!_appState.isPlaying) {
      _appState.togglePlayPause();
    }
    if (openPlayer) {
      Navigator.of(context).pushNamed('/player');
    }
  }

  void _toggleTrackPlayPause(DundaAlbumTrack track) {
    if (_activeTrackId == track.id) {
      _appState.togglePlayPause();
    } else {
      _playTrack(track);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final album = widget.album;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 72,
                bottom: bottomPadding + 108,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Album Cover Hero at Top
                    _buildAlbumCoverHero(album),
                    const SizedBox(height: 18),

                    // Play & Shuffle Actions
                    _buildActionRow(album),
                    const SizedBox(height: 20),

                    // Section Header for Songs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Songs',
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${album.trackCount} tracks',
                          style: DundaTypography.labelMd(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Album Songs Card
                    _buildTrackListCard(album),
                    const SizedBox(height: 24),

                    // Album Data Footnote at Bottom
                    _buildAlbumFootnote(album),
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
            child: _buildHeader(topPadding, album),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 10,
            child: _buildMiniPlayer(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding, DundaAlbumData album) {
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
            height: 58,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(
                        album.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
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
                          DownloadOfflineIcon(
                            key: const Key('album_download_button'),
                            size: 22,
                            buttonSize: 40,
                            color: DundaColors.onSurface,
                            isDownloaded: _appState.isAlbumDownloaded(album.id),
                            onToggle: () {
                              final wasDownloaded =
                                  _appState.isAlbumDownloaded(album.id);
                              _appState.toggleDownloadAlbum(
                                album.id,
                                trackTitles: album.tracks.map((t) => t.title),
                              );
                              showDundaToast(
                                context,
                                wasDownloaded
                                    ? 'Removed "${album.title}" from downloads'
                                    : 'Downloaded "${album.title}" & added to Library',
                              );
                            },
                          ),
                          LibraryToggleButton(
                            isInLibrary: _appState.isAlbumInLibrary(album.id),
                            onToggle: () {
                              final wasInLibrary =
                                  _appState.isAlbumInLibrary(album.id);
                              _appState.toggleAlbumInLibrary(album.id);
                              showDundaToast(
                                context,
                                wasInLibrary
                                    ? 'Removed "${album.title}" from Library'
                                    : 'Added "${album.title}" to Library',
                              );
                            },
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

  Widget _buildAlbumCoverHero(DundaAlbumData album) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double coverSize = math.min(constraints.maxWidth * 0.64, 232);

        return Column(
          children: [
            Container(
              width: coverSize,
              height: coverSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.secondary.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                album.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: DundaColors.primaryContainer,
                  child: const Icon(
                    Icons.album_rounded,
                    color: DundaColors.secondary,
                    size: 72,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                '${album.isSingle ? 'SINGLE' : 'ALBUM'} • ${album.year}',
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w800,
                ).copyWith(letterSpacing: 1.0),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              album.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.headlineXl(
                color: DundaColors.onSurface,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed('/artist'),
              child: Text(
                album.artist,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.titleSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${album.genre} • ${album.trackCount} ${album.isSingle ? 'song' : 'songs'} • ${album.totalDuration}',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  void _playEntireRelease(DundaAlbumData album, {bool openPlayer = true}) {
    if (album.tracks.isEmpty) return;
    setState(() => _activeTrackId = album.tracks.first.id);
    _appState.playRelease(
      releaseTitle: album.title,
      trackTitles: album.tracks.map((t) => t.title).toList(),
    );
    if (openPlayer) {
      Navigator.of(context).pushNamed('/player');
    }
  }

  Widget _buildActionRow(DundaAlbumData album) {
    return Row(
      children: [
        Expanded(
          child: PressableScaleButton(
            pressedScale: 0.97,
            onTap: () => _playEntireRelease(album, openPlayer: true),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 22,
                    color: DundaColors.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      album.isSingle ? 'Play Single' : 'Play Album',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onPrimary,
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
        Expanded(
          child: PressableScaleButton(
            pressedScale: 0.97,
            onTap: () {
              if (!_appState.isShuffleEnabled) {
                _appState.toggleShuffle();
              }
              if (album.tracks.isNotEmpty) {
                _playTrack(album.tracks.last, openPlayer: true);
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
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Shuffle',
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
      ],
    );
  }

  Widget _buildTrackListCard(DundaAlbumData album) {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < album.tracks.length; i++) ...[
            SwipeableSongRow(
              songKey: 'album_${album.id}_${album.tracks[i].id}',
              songTitle: album.tracks[i].title,
              child: _buildTrackRow(album.tracks[i]),
            ),
            if (i < album.tracks.length - 1)
              Divider(
                height: 1,
                indent: 54,
                endIndent: 12,
                color: DundaColors.surfaceDim.withValues(alpha: 0.9),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackRow(DundaAlbumTrack track) {
    final isCurrent = _activeTrackId == track.id;
    final isPlayingCurrent = isCurrent && _appState.isPlaying;

    return InkWell(
      onTap: () => _playTrack(track, openPlayer: true),
      child: Container(
        color: isCurrent
            ? DundaColors.primaryContainer.withValues(alpha: 0.18)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Center(
                child: isCurrent
                    ? const Icon(
                        Icons.graphic_eq_rounded,
                        size: 18,
                        color: DundaColors.secondary,
                      )
                    : Text(
                        '${track.trackNumber}',
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          track.title,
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
                      if (track.isExplicit) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceDim,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'E',
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w800,
                            ).copyWith(fontSize: 9),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            AddToLibraryIcon(
              size: 18,
              isInLibrary: _appState.isSongInLibrary(track.title),
              onAdd: () {
                _appState.addSongToLibrary(track.title);
                showDundaToast(context, 'Added "${track.title}" to Songs');
              },
            ),
            DownloadOfflineIcon(
              size: 18,
              buttonSize: 28,
              isDownloaded: _appState.isSongDownloaded(track.title),
              onToggle: () {
                final wasDownloaded = _appState.isSongDownloaded(track.title);
                _appState.toggleDownloadSong(track.title);
                showDundaToast(
                  context,
                  wasDownloaded
                      ? 'Removed "${track.title}" from downloads'
                      : 'Downloaded "${track.title}" & added to Library',
                );
              },
            ),
            PressableScaleButton(
              pressedScale: 0.88,
              onTap: () => showAddToPlaylistSheet(
                context,
                title: track.title,
                artist: track.artist,
                albumTitle: widget.album.title,
                duration: track.duration,
                imageUrl: widget.album.imageUrl,
              ),
              child: const SizedBox(
                width: 28,
                height: 28,
                child: Icon(
                  Icons.playlist_add_rounded,
                  size: 18,
                  color: DundaColors.secondary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 36,
              child: Text(
                track.duration,
                textAlign: TextAlign.right,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(fontSize: 11.5),
              ),
            ),
            const SizedBox(width: 10),
            PressableScaleButton(
              pressedScale: 0.90,
              onTap: () => _toggleTrackPlayPause(track),
              child: Container(
                width: 32,
                height: 32,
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
                  size: 18,
                  color:
                      isCurrent ? DundaColors.primary : DundaColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumFootnote(DundaAlbumData album) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: DundaColors.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ALBUM INFORMATION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFootnoteRow('Released', album.releaseDate),
          const SizedBox(height: 6),
          _buildFootnoteRow(
            'Tracks & Runtime',
            '${album.trackCount} songs • ${album.totalDuration}',
          ),
          const SizedBox(height: 6),
          _buildFootnoteRow('Genre', album.genre),
          const SizedBox(height: 6),
          _buildFootnoteRow('Label', album.label),
          const SizedBox(height: 6),
          _buildFootnoteRow('Produced By', album.producerCredit),
          const SizedBox(height: 6),
          _buildFootnoteRow('Audio Quality', album.audioQualityNote),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: DundaColors.surfaceDim.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 10),
          Text(
            album.copyrightNotice,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(fontSize: 11.5, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildFootnoteRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniPlayer() {
    return const DundaMiniPlayer(
      padding: EdgeInsets.symmetric(horizontal: 12),
    );
  }
}
