import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Spotify / Apple Music–style horizontal swipe actions wrapper for song rows.
///
/// - Swipe right (`startToEnd`): adds the song to the Up Next queue.
/// - Swipe left (`endToStart`): adds the song to Library Songs, or removes it
///   if it is already saved in the library.
class SwipeableSongRow extends StatelessWidget {
  final String songKey;
  final String songTitle;
  final Widget child;
  final VoidCallback? onQueue;
  final VoidCallback? onToggleLibrary;

  const SwipeableSongRow({
    super.key,
    required this.songKey,
    required this.songTitle,
    required this.child,
    this.onQueue,
    this.onToggleLibrary,
  });

  @override
  Widget build(BuildContext context) {
    final appState = DundaStateController.instance;
    final isInLibrary = appState.isSongInLibrary(songTitle);

    return Dismissible(
      key: ValueKey<String>('swipe_song_$songKey'),
      direction: DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.28,
        DismissDirection.endToStart: 0.28,
      },
      movementDuration: const Duration(milliseconds: 200),
      background: Container(
        color: DundaColors.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.queue_music_rounded,
              color: DundaColors.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'Add to Queue',
              style: DundaTypography.labelMd(
                color: DundaColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        color: isInLibrary
            ? const Color(0xFFD93025)
            : DundaColors.primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isInLibrary ? 'Remove' : 'Add to Songs',
              style: DundaTypography.labelMd(
                color: isInLibrary ? Colors.white : DundaColors.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isInLibrary
                  ? Icons.remove_circle_outline_rounded
                  : Icons.add_circle_outline_rounded,
              color: isInLibrary ? Colors.white : DundaColors.secondary,
              size: 22,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        HapticFeedback.lightImpact();
        if (direction == DismissDirection.startToEnd) {
          if (onQueue != null) {
            onQueue!();
          } else {
            appState.addToQueue(songTitle);
            _showFeedback(context, 'Added "$songTitle" to Up Next');
          }
        } else if (direction == DismissDirection.endToStart) {
          if (onToggleLibrary != null) {
            onToggleLibrary!();
          } else if (isInLibrary) {
            appState.removeSongFromLibrary(songTitle);
            _showFeedback(context, 'Removed "$songTitle" from Songs');
          } else {
            appState.addSongToLibrary(songTitle);
            _showFeedback(context, 'Added "$songTitle" to Songs');
          }
        }
        return false;
      },
      child: child,
    );
  }

  void _showFeedback(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}
