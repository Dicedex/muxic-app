import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../screens/music_player_screen.dart';
import '../state/dunda_state_controller.dart';
import 'dunda_motion.dart';

/// Shared frosted-glass collapsed Now Playing mini player styled after the
/// Radio collapsed mini player. Supports:
/// - Horizontal swipe left/right to skip to Next / Previous track
/// - Vertical swipe up (or tap) to expand into full-screen Now Playing
/// - Library quick save/remove toggle icon
/// - Explicit Close (`X`) icon (or swipe-down) to completely cancel/hide playback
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
  final VoidCallback? onClose;

  const DundaMiniPlayer({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    this.maxWidth = 460,
    this.useShortTitle = false,
    this.titleOverride,
    this.subtitleOverride,
    this.artworkUrlOverride,
    this.onTap,
    this.onTogglePlayPause,
    this.onNext,
    this.onPrevious,
    this.onClose,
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
        if (!appState.isMiniPlayerVisible) {
          return const SizedBox.shrink();
        }

        final track = appState.currentTrack;
        final isPlaying = appState.isPlaying;
        final isSaved = appState.isCurrentTrackLiked;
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
                      (_verticalDragOffset + details.delta.dy).clamp(-56.0, 48.0);
                  if (next != _verticalDragOffset) {
                    setState(() => _verticalDragOffset = next);
                  }
                },
                onVerticalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  final shouldExpand =
                      _verticalDragOffset <= -24 || velocity < -180;
                  final shouldDismiss =
                      _verticalDragOffset >= 28 || velocity > 240;
                  if (_verticalDragOffset != 0.0) {
                    setState(() => _verticalDragOffset = 0.0);
                  }
                  if (shouldExpand) {
                    _expandNowPlaying();
                  } else if (shouldDismiss) {
                    (widget.onClose ?? appState.dismissMiniPlayer)();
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHighest
                              .withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                DundaColors.surfaceDim.withValues(alpha: 0.75),
                            width: 1,
                          ),
                          boxShadow: DundaElevation.cardHigh,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 6, 9),
                              child: Row(
                                children: [
                                  // Artwork Thumbnail (matching Radio 46x46 rounded 10)
                                  GestureDetector(
                                    onTap: _expandNowPlaying,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        width: 46,
                                        height: 46,
                                        child: Image.network(
                                          displayArt,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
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
                                  ),
                                  const SizedBox(width: 12),

                                  // Title + Status Subtitle (tap expands full player)
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _expandNowPlaying,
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
                                              style: DundaTypography.labelMd(
                                                color: DundaColors.onSurface,
                                                fontWeight: FontWeight.w700,
                                              ).copyWith(fontSize: 13),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              displaySubtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: DundaTypography.labelSm(
                                                color:
                                                    DundaColors.onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),

                                  // Radio-style Wave Indicator Bars (static for crispness & test stability)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(4, (i) {
                                      final h = isPlaying
                                          ? (i.isEven ? 14.0 : 8.5)
                                          : 5.5;
                                      return Container(
                                        width: 2.5,
                                        height: h,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isPlaying
                                              ? DundaColors.secondary
                                              : DundaColors.onSurfaceVariant
                                                  .withValues(alpha: 0.4),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      );
                                    }),
                                  ),
                                  const SizedBox(width: 4),

                                  // Play / Pause Icon
                                  PressableScaleButton(
                                    pressedScale: 0.90,
                                    onTap: widget.onTogglePlayPause ??
                                        appState.togglePlayPause,
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Icon(
                                        isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        color: DundaColors.onSurface,
                                        size: 22,
                                      ),
                                    ),
                                  ),

                                  // Library Save / Check Toggle Icon
                                  PressableScaleButton(
                                    pressedScale: 0.90,
                                    onTap: appState.toggleLikeCurrentTrack,
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Icon(
                                        isSaved
                                            ? Icons.check_circle_rounded
                                            : Icons.add_circle_outline_rounded,
                                        color: isSaved
                                            ? DundaColors.secondary
                                            : DundaColors.onSurface,
                                        size: 20,
                                      ),
                                    ),
                                  ),

                                  // Close / Cancel Mini Player Icon
                                  Tooltip(
                                    message: 'Close player',
                                    child: PressableScaleButton(
                                      pressedScale: 0.90,
                                      onTap: widget.onClose ??
                                          appState.dismissMiniPlayer,
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.close_rounded,
                                          color: DundaColors.onSurface,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Subtle Flush Bottom Progress Bar
                            Container(
                              height: 2.5,
                              width: double.infinity,
                              color:
                                  DundaColors.surfaceDim.withValues(alpha: 0.8),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: DundaColors.secondary,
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
          ),
        );
      },
    );
  }
}
