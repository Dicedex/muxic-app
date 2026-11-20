import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';

/// Full-screen Now Playing interface inspired by Spotify, Apple Music, and Deezer,
/// styled with Dunda's Royal Indigo (#3B28CC) and Acid Yellow (#E9E900) palette.
class DundaMusicPlayerScreen extends StatefulWidget {
  const DundaMusicPlayerScreen({super.key});

  @override
  State<DundaMusicPlayerScreen> createState() => _DundaMusicPlayerScreenState();
}

class _DundaMusicPlayerScreenState extends State<DundaMusicPlayerScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  int _activeBottomTab = 0; // 0 = Live Lyrics, 1 = Up Next Queue

  bool get _isPlaying => _appState.isPlaying;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final track = _appState.currentTrack;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DundaColors.secondary.withValues(alpha: 0.10),
              DundaColors.surface,
              DundaColors.surface,
            ],
            stops: const [0.0, 0.42, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              top: topPadding + 6,
              bottom: bottomPadding + 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Subtle Apple Music / Spotify Top Grab Handle
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: DundaColors.onSurfaceVariant
                              .withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),

                    // Top Navigation & Context Header
                    _buildHeaderBar(track),
                    const SizedBox(height: 16),

                    // Hero Square Artwork (Apple Music Scale-on-Play)
                    _buildArtworkHero(track),
                    const SizedBox(height: 24),

                    // Track Title, Artist, Producer & Downloaded Status
                    _buildTrackMetadata(track),
                    const SizedBox(height: 18),

                    // Interactive Scrubber Slider & Quality Badge
                    _buildProgressScrubber(track),
                    const SizedBox(height: 14),

                    // Transport Controls (Shuffle, Prev, Play/Pause, Next, Repeat)
                    _buildTransportControls(),
                    const SizedBox(height: 20),

                    // Bottom Action Bar (Lyrics, Devices, Share, Queue)
                    _buildBottomActionStrip(),
                    const SizedBox(height: 18),

                    // Spotify-Style Live Lyrics Card / Interactive Up Next Queue
                    _buildLyricsOrQueueCard(track),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _goBack,
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 28,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PLAYING FROM LIBRARY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 1.1),
                ),
                const SizedBox(height: 1),
                Text(
                  track.genreStationSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LibraryToggleButton(
            isInLibrary: _appState.isCurrentTrackLiked,
            onToggle: () {
              final wasInLibrary = _appState.isCurrentTrackLiked;
              _appState.toggleLikeCurrentTrack();
              _showSnack(
                wasInLibrary
                    ? 'Removed "${track.title}" from Library'
                    : 'Added "${track.title}" to Library',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkHero(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double size = math.min(constraints.maxWidth, 340);

          return Center(
            child: AnimatedScale(
              scale: _isPlaying ? 1.0 : 0.93,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: DundaColors.secondary
                          .withValues(alpha: _isPlaying ? 0.24 : 0.12),
                      blurRadius: _isPlaying ? 32 : 16,
                      offset: Offset(0, _isPlaying ? 16 : 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: DundaNetworkImage(
                  url: track.artworkUrl,
                  fit: BoxFit.cover,
                  errorWidget: Container(
                    color: DundaColors.primaryContainer,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.album_rounded,
                      size: 84,
                      color: DundaColors.secondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrackMetadata(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineXl(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.download_done_rounded,
                      size: 13,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Downloaded',
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed('/artist'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: DundaColors.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed('/artist'),
            child: Text(
              track.producerCredit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressScrubber(DundaTrack track) {
    final qualityLabel = _appState.isLiteMode ? 'DATA SAVER' : 'HI-FI AUDIO';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: DundaColors.secondary,
              inactiveTrackColor: DundaColors.surfaceDim,
              thumbColor: DundaColors.secondary,
              overlayColor: DundaColors.secondary.withValues(alpha: 0.14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              trackShape: const RoundedRectSliderTrackShape(),
            ),
            child: Slider(
              value: _appState.playbackProgress.clamp(0.0, 1.0),
              onChanged: _appState.seekToFraction,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _appState.formattedCurrentPosition,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                PressableScaleButton(
                  pressedScale: 0.94,
                  onTap: _appState.toggleLiteMode,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      qualityLabel,
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w800,
                      ).copyWith(fontSize: 9.5, letterSpacing: 0.8),
                    ),
                  ),
                ),
                Text(
                  track.formattedDuration,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportControls() {
    final shuffleOn = _appState.isShuffleEnabled;
    final repeatOn = _appState.isRepeatEnabled;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Shuffle
          _buildModeIconButton(
            icon: Icons.shuffle_rounded,
            isActive: shuffleOn,
            onTap: _appState.toggleShuffle,
          ),

          // Skip Previous
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _appState.previousTrack,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  Icons.skip_previous_rounded,
                  size: 38,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Hero Play / Pause Button
          PressableScaleButton(
            pressedScale: 0.93,
            onTap: _appState.togglePlayPause,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.secondary.withValues(alpha: 0.34),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 38,
                color: DundaColors.primary,
              ),
            ),
          ),

          // Skip Next
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _appState.nextTrack,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  Icons.skip_next_rounded,
                  size: 38,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Repeat
          _buildModeIconButton(
            icon: repeatOn ? Icons.repeat_one_rounded : Icons.repeat_rounded,
            isActive: repeatOn,
            onTap: _appState.toggleRepeat,
          ),
        ],
      ),
    );
  }

  Widget _buildModeIconButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      pressedScale: 0.90,
      onTap: onTap,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive
                  ? DundaColors.secondary
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 3),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: isActive ? 1.0 : 0.0,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: DundaColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionStrip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildBottomToolIcon(
            icon: Icons.lyrics_outlined,
            isActive: _activeBottomTab == 0,
            tooltip: 'Lyrics',
            onTap: () => setState(() => _activeBottomTab = 0),
          ),
          _buildBottomToolIcon(
            icon: Icons.speaker_group_outlined,
            isActive: false,
            tooltip: 'Audio Output',
            onTap: () => _showSnack('Playing on Phone Audio'),
          ),
          _buildBottomToolIcon(
            icon: Icons.ios_share_rounded,
            isActive: false,
            tooltip: 'Share',
            onTap: () => Navigator.of(context).pushNamed('/share-lyric'),
          ),
          _buildBottomToolIcon(
            icon: Icons.queue_music_rounded,
            isActive: _activeBottomTab == 1,
            tooltip: 'Up Next',
            onTap: () => setState(() => _activeBottomTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomToolIcon({
    required IconData icon,
    required bool isActive,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: PressableScaleButton(
        pressedScale: 0.90,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Icon(
              icon,
              size: 22,
              color: isActive
                  ? DundaColors.secondary
                  : DundaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLyricsOrQueueCard(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Clean Segmented Switcher (Live Lyrics / Up Next)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: PressableScaleButton(
                    pressedScale: 0.98,
                    onTap: () => setState(() => _activeBottomTab = 0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeBottomTab == 0
                            ? DundaColors.secondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Live Lyrics',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: _activeBottomTab == 0
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PressableScaleButton(
                    pressedScale: 0.98,
                    onTap: () => setState(() => _activeBottomTab = 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeBottomTab == 1
                            ? DundaColors.secondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Up Next (${DundaStateController.catalogTracks.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: _activeBottomTab == 1
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_activeBottomTab == 0)
            _buildSpotifyStyleLyricsCard(track)
          else
            _buildUpNextQueueCard(track),
        ],
      ),
    );
  }

  Widget _buildSpotifyStyleLyricsCard(DundaTrack track) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            DundaColors.secondary,
            Color(0xFF251694),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: DundaColors.secondary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mic_rounded,
                    size: 16,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'SYNCED LYRICS',
                    style: DundaTypography.labelSm(
                      color: DundaColors.primary,
                      fontWeight: FontWeight.w800,
                    ).copyWith(letterSpacing: 1.2),
                  ),
                ],
              ),
              PressableScaleButton(
                pressedScale: 0.94,
                onTap: () => Navigator.of(context).pushNamed('/share-lyric'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'Card',
                    style: DundaTypography.labelSm(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Natotela sana mukwai, wandekela nalila...',
            style: DundaTypography.titleSm(
              color: Colors.white.withValues(alpha: 0.52),
              fontWeight: FontWeight.w600,
            ).copyWith(height: 1.45),
          ),
          const SizedBox(height: 10),
          Text(
            'Nkosa nga naba na iwe, munsungilile...',
            style: DundaTypography.headlineLg(
              color: Colors.white,
            ).copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.32,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Chililila chandi chimoneke kuli banono...',
            style: DundaTypography.titleSm(
              color: Colors.white.withValues(alpha: 0.62),
              fontWeight: FontWeight.w600,
            ).copyWith(height: 1.45),
          ),
          const SizedBox(height: 12),
          Text(
            '${track.artist} • Verse 2',
            style: DundaTypography.bodySm(
              color: DundaColors.primary.withValues(alpha: 0.90),
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildUpNextQueueCard(DundaTrack current) {
    final tracks = DundaStateController.catalogTracks;

    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < tracks.length; i++) ...[
            InkWell(
              onTap: () => _appState.selectTrackById(tracks[i].id),
              child: Container(
                color: tracks[i].id == current.id
                    ? DundaColors.primaryContainer.withValues(alpha: 0.20)
                    : Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Image.network(
                          tracks[i].artworkUrl,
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
                          Text(
                            tracks[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: tracks[i].id == current.id
                                  ? DundaColors.secondary
                                  : DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            tracks[i].artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (tracks[i].id == current.id)
                      const Icon(
                        Icons.graphic_eq_rounded,
                        size: 20,
                        color: DundaColors.secondary,
                      )
                    else
                      Text(
                        tracks[i].formattedDuration,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (i < tracks.length - 1)
              Divider(
                height: 1,
                indent: 70,
                endIndent: 14,
                color: DundaColors.surfaceDim.withValues(alpha: 0.9),
              ),
          ],
        ],
      ),
    );
  }
}
