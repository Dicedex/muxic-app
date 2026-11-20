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
                  color: isInLibrary
                      ? DundaColors.secondary
                      : DundaColors.onSurface,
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
  final Color color;

  const AddToLibraryIcon({
    super.key,
    required this.isInLibrary,
    required this.onAdd,
    this.size = 20,
    this.color = DundaColors.onSurface,
  });

  @override
  Widget build(BuildContext context) {
    if (isInLibrary) return const SizedBox.shrink();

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
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
