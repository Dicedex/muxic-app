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
    this.size = 36,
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
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: isInLibrary
                      ? DundaColors.secondary
                      : DundaColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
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
                        ? DundaColors.primary
                        : DundaColors.secondary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
