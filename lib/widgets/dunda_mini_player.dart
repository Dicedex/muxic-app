import 'package:flutter/material.dart';
import '../main.dart';
import '../screens/music_player_screen.dart';
import '../state/dunda_state_controller.dart';

/// Shared redesigned floating Now Playing popup bar docked across Dunda screens.
/// Uses a high-contrast Royal Indigo (`DundaColors.secondary`) capsule with crisp
/// Acid Yellow (`DundaColors.primary`) accents, live artwork, progress bar,
/// swipe-left/right track skipping, and slide-up expansion into Now Playing.
class DundaMiniPlayer extends StatefulWidget {
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final bool useShortTitle;
  final String? titleOverride;
  final String? subtitleOverride;
  final String? artworkUrlOverride;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const DundaMiniPlayer({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    this.maxWidth = 512,
    this.useShortTitle = false,
    this.titleOverride,
    this.subtitleOverride,
    this.artworkUrlOverride,
    this.onTap,
    this.onTogglePlayPause,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<DundaMiniPlayer> createState() => _DundaMiniPlayerState();
}

class _DundaMiniPlayerState extends State<DundaMiniPlayer> {
  double _verticalDragOffset = 0.0;

  void _expandNowPlaying() {
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      DundaMusicPlayerScreen.open(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = DundaStateController.instance;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final track = appState.currentTrack;
        final isPlaying = appState.isPlaying;
        final progress = appState.playbackProgress.clamp(0.04, 1.0);

        final displayTitle = widget.titleOverride ??
            (widget.useShortTitle ? track.shortMiniPlayerTitle : track.title);
        final displaySubtitle = widget.subtitleOverride ??
            (widget.useShortTitle ? track.genreStationSubtitle : track.artist);
        final displayArt = widget.artworkUrlOverride ?? track.artworkUrl;

        return Padding(
          padding: widget.padding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widget.maxWidth),
              child: GestureDetector(
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity < -120) {
                    (widget.onNext ?? appState.nextTrack)();
                  } else if (velocity > 120) {
                    (widget.onPrevious ?? appState.previousTrack)();
                  }
                },
                onVerticalDragUpdate: (details) {
                  final next =
                      (_verticalDragOffset + details.delta.dy).clamp(-56.0, 0.0);
                  if (next != _verticalDragOffset) {
                    setState(() => _verticalDragOffset = next);
                  }
                },
                onVerticalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  final shouldExpand =
                      _verticalDragOffset <= -24 || velocity < -180;
                  if (_verticalDragOffset != 0.0) {
                    setState(() => _verticalDragOffset = 0.0);
                  }
                  if (shouldExpand) {
                    _expandNowPlaying();
                  }
                },
                onVerticalDragCancel: () {
                  if (_verticalDragOffset != 0.0) {
                    setState(() => _verticalDragOffset = 0.0);
                  }
                },
                child: AnimatedContainer(
                  duration: _verticalDragOffset == 0.0
                      ? const Duration(milliseconds: 180)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  transform:
                      Matrix4.translationValues(0.0, _verticalDragOffset, 0.0),
                  child: PressableScaleButton(
                    pressedScale: 0.985,
                    onTap: _expandNowPlaying,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            DundaColors.secondary,
                            Color(0xFF261796),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                DundaColors.secondary.withValues(alpha: 0.30),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Subtle top pill hint for slide-up expansion
                          Container(
                            width: 28,
                            height: 3,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
                            child: Row(
                              children: [
                                // Track Artwork Thumbnail with Playing Ring
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: isPlaying
                                          ? DundaColors.primary
                                              .withValues(alpha: 0.85)
                                          : Colors.white
                                              .withValues(alpha: 0.18),
                                      width: 1.5,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9.5),
                                    child: Image.network(
                                      displayArt,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: DundaColors.primaryContainer,
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.music_note_rounded,
                                          color: DundaColors.secondary,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),

                                // Track Title + Live Status Subtitle
                                Expanded(
                                  child: AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    layoutBuilder:
                                        (currentChild, previousChildren) {
                                      return Stack(
                                        alignment: Alignment.centerLeft,
                                        children: [
                                          ...previousChildren,
                                          if (currentChild != null)
                                            currentChild,
                                        ],
                                      );
                                    },
                                    child: Column(
                                      key: ValueKey<String>(
                                        '$displayTitle|$displaySubtitle',
                                      ),
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          displayTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.titleSm(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ).copyWith(
                                              fontSize: 13.5, height: 1.2),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            if (isPlaying) ...[
                                              const Icon(
                                                Icons.graphic_eq_rounded,
                                                size: 13,
                                                color: DundaColors.primary,
                                              ),
                                              const SizedBox(width: 4),
                                            ] else ...[
                                              Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.45),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                            ],
                                            Expanded(
                                              child: Text(
                                                displaySubtitle,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: DundaTypography.bodySm(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.80),
                                                ).copyWith(fontSize: 11.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),

                                // Skip Next Control
                                PressableScaleButton(
                                  pressedScale: 0.90,
                                  onTap: widget.onNext ?? appState.nextTrack,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.skip_next_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),

                                // Play / Pause Accent Button
                                PressableScaleButton(
                                  pressedScale: 0.92,
                                  onTap: widget.onTogglePlayPause ??
                                      appState.togglePlayPause,
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: const BoxDecoration(
                                      color: DundaColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: DundaColors.secondary,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Flush Bottom Progress Track
                          Container(
                            height: 3,
                            width: double.infinity,
                            color: Colors.white.withValues(alpha: 0.18),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: DundaColors.primary,
                                  borderRadius: BorderRadius.horizontal(
                                    right: Radius.circular(9999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
