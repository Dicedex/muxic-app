import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import 'dunda_motion.dart';

/// Shared document scaffold for all Dunda Legal screens
/// (Privacy Policy, Terms of Service, Music Rights & Artist Pay).
/// Uses high-contrast dark ink (`DundaColors.onSurface` / `onSurfaceVariant`)
/// for all headings, sub-headings, and icons across clean frosted light surfaces.
class DundaLegalDocumentShell extends StatefulWidget {
  final String headerTitle;
  final String fallbackRoute;
  final String trustLabel;
  final String trustSublabel;
  final List<Widget> children;

  const DundaLegalDocumentShell({
    super.key,
    required this.headerTitle,
    required this.trustLabel,
    required this.trustSublabel,
    required this.children,
    this.fallbackRoute = '/profile',
  });

  @override
  State<DundaLegalDocumentShell> createState() =>
      _DundaLegalDocumentShellState();
}

class _DundaLegalDocumentShellState extends State<DundaLegalDocumentShell> {
  bool _isCloseHovered = false;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: mediaQuery.size.height,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: topPadding + 78,
                    bottom: bottomPadding + 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...widget.children,
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.lock_outline_rounded,
                                      size: 16,
                                      color: DundaColors.onSurface,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        widget.trustLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DundaTypography.labelMd(
                                          color: DundaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.trustSublabel,
                                  textAlign: TextAlign.center,
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.onSurfaceVariant,
                                    letterSpacing: 0.5,
                                  ).copyWith(fontSize: 10),
                                ),
                              ],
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
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(top: topPadding),
                  decoration: BoxDecoration(
                    color: DundaColors.surface.withValues(alpha: 0.90),
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: SizedBox(
                    height: 64,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MouseRegion(
                            onEnter: (_) =>
                                setState(() => _isCloseHovered = true),
                            onExit: (_) =>
                                setState(() => _isCloseHovered = false),
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pushReplacementNamed(
                                    widget.fallbackRoute,
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerHigh,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: DundaColors.surfaceDim
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 22,
                                  color: _isCloseHovered
                                      ? DundaColors.onSurface
                                      : DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                widget.headerTitle,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ).copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 44, height: 44),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows consistent statutory/legal dialog popups with dark headings.
void showLegalInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: DundaColors.surfaceDim.withValues(alpha: 0.85),
        ),
      ),
      title: Text(
        title,
        style: DundaTypography.headlineMd(
          color: DundaColors.onSurface,
        ).copyWith(fontWeight: FontWeight.w800),
      ),
      content: Text(
        message,
        style: DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            'OK',
            style: DundaTypography.labelMd(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class DundaLegalMetaBanner extends StatelessWidget {
  final String badgeText;
  final IconData badgeIcon;
  final String categoryLabel;
  final IconData categoryIcon;
  final String title;
  final String subtitle;

  const DundaLegalMetaBanner({
    super.key,
    required this.badgeText,
    required this.badgeIcon,
    required this.categoryLabel,
    required this.categoryIcon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: DundaColors.surfaceDim.withValues(alpha: 0.85),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      badgeIcon,
                      size: 15,
                      color: DundaColors.onSurface,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      badgeText,
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    categoryIcon,
                    size: 16,
                    color: DundaColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    categoryLabel,
                    style: DundaTypography.labelMd(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: DundaColors.onSurface,
                  width: 4,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DundaTypography.headlineLg(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.55,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DundaLegalMetaPill extends StatelessWidget {
  final IconData icon;
  final String prefix;
  final String value;

  const DundaLegalMetaPill({
    super.key,
    required this.icon,
    required this.prefix,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: DundaColors.surfaceDim.withValues(alpha: 0.8),
        ),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: DundaColors.onSurface),
          const SizedBox(width: 6),
          RichText(
            text: TextSpan(
              style: DundaTypography.labelMd(
                color: DundaColors.onSurfaceVariant,
              ),
              children: [
                TextSpan(text: prefix),
                TextSpan(
                  text: value,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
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
}

class DundaLegalSectionHeader extends StatelessWidget {
  final String title;
  final String trailing;

  const DundaLegalSectionHeader({
    super.key,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, right: 2, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: DundaColors.onSurface,
                    width: 4,
                  ),
                ),
              ),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: DundaTypography.labelMd(
              color: DundaColors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class DundaLegalSummaryTileData {
  final IconData icon;
  final String title;
  final String description;

  const DundaLegalSummaryTileData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class DundaLegalSummaryCard extends StatelessWidget {
  final String eyebrow;
  final String durationLabel;
  final List<DundaLegalSummaryTileData> tiles;

  const DundaLegalSummaryCard({
    super.key,
    required this.eyebrow,
    required this.durationLabel,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.75),
          ),
          boxShadow: DundaElevation.cardLow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: DundaColors.onSurface,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          eyebrow,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  durationLabel,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildTile(tiles[i])),
                    const SizedBox(width: 8),
                    if (i + 1 < tiles.length)
                      Expanded(child: _buildTile(tiles[i + 1]))
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTile(DundaLegalSummaryTileData tile) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: DundaColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: DundaColors.surfaceDim.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(tile.icon, size: 17, color: DundaColors.onSurface),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tile.title,
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            tile.description,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class DundaLegalAccordionCard extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final bool isOpen;
  final VoidCallback onTap;
  final Widget body;

  const DundaLegalAccordionCard({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.isOpen,
    required this.onTap,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOpen
            ? DundaColors.surfaceContainer
            : DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOpen
              ? DundaColors.onSurface.withValues(alpha: 0.16)
              : DundaColors.surfaceDim.withValues(alpha: 0.8),
        ),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isOpen
                              ? DundaColors.onSurface
                              : DundaColors.surfaceDim.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          number,
                          style: DundaTypography.headlineMd(
                            color: isOpen
                                ? Colors.white
                                : DundaColors.onSurface,
                          ).copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              subtitle,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ).copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: 24,
                    color: DundaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (isOpen)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: body,
            ),
        ],
      ),
    );
  }
}

class DundaLegalBulletItem extends StatelessWidget {
  final String boldPrefix;
  final String text;

  const DundaLegalBulletItem({
    super.key,
    required this.boldPrefix,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: DundaColors.onSurface,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontSize: 13, height: 1.625),
              children: [
                TextSpan(
                  text: boldPrefix,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontSize: 13,
                    height: 1.625,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
