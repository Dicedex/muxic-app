import 'package:flutter/material.dart';
import '../main.dart';

/// Header toggle button that adds an item to the user's library (`+`) or shows
/// a checkmark (`✓`) when already saved, removing it on tap.
class LibraryToggleButton extends StatelessWidget {
  final bool isInLibrary;
  final VoidCallback onToggle;
  final double size;

  const LibraryToggleButton({
    super.key,
    required this.isInLibrary,
    required this.onToggle,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return Semantics(
      button: true,
      label: isInLibrary ? 'Remove from Library' : 'Add to Library',
      child: Tooltip(
        message: isInLibrary ? 'In Library (tap to remove)' : 'Add to Library',
        child: PressableScaleButton(
          pressedScale: 0.90,
          onTap: onToggle,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: child,
                ),
                child: Icon(
                  isInLibrary ? Icons.check_rounded : Icons.add_rounded,
                  key: ValueKey<bool>(isInLibrary),
                  color: isInLibrary ? p.accent : p.onSurface,
                  size: size,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bare `+` icon shown on songs, albums, or playlists that are not yet in the
/// user's library. Disappears completely once the item is added.
class AddToLibraryIcon extends StatelessWidget {
  final bool isInLibrary;
  final VoidCallback onAdd;
  final double size;
  final Color? color;

  const AddToLibraryIcon({
    super.key,
    required this.isInLibrary,
    required this.onAdd,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (isInLibrary) return const SizedBox.shrink();
    final p = DundaPalette.of(context);

    return Semantics(
      button: true,
      label: 'Add to Library',
      child: Tooltip(
        message: 'Add to Library',
        child: PressableScaleButton(
          pressedScale: 0.88,
          onTap: onAdd,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: Icon(
                Icons.add_rounded,
                size: size,
                color: color ?? p.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bare offline download toggle icon used across Songs, Albums, Playlists, and Player screens.
/// Shows an outline download icon before downloading and a checkmark download badge once saved offline.
class DownloadOfflineIcon extends StatelessWidget {
  final bool isDownloaded;
  final VoidCallback onToggle;
  final double size;
  final double buttonSize;
  final Color? color;

  const DownloadOfflineIcon({
    super.key,
    required this.isDownloaded,
    required this.onToggle,
    this.size = 20,
    this.buttonSize = 32,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return Semantics(
      button: true,
      label: isDownloaded ? 'Downloaded offline' : 'Download offline',
      child: Tooltip(
        message: isDownloaded
            ? 'Downloaded offline (tap to remove)'
            : 'Download for offline listening',
        child: PressableScaleButton(
          pressedScale: 0.88,
          onTap: onToggle,
          child: SizedBox(
            width: buttonSize,
            height: buttonSize,
            child: Center(
              child: Icon(
                isDownloaded
                    ? Icons.download_done_rounded
                    : Icons.download_for_offline_outlined,
                size: size,
                color: isDownloaded ? p.accent : (color ?? p.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Consistent floating confirmation SnackBar for download & library actions.
void showDundaToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}
