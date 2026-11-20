import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';

/// Screen 9: Dunda — Share Lyric Card (WhatsApp Status & SoundCode Studio)
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaShareLyricCardScreen extends StatefulWidget {
  const DundaShareLyricCardScreen({super.key});

  @override
  State<DundaShareLyricCardScreen> createState() =>
      _DundaShareLyricCardScreenState();
}

class _DundaShareLyricCardScreenState extends State<DundaShareLyricCardScreen>
    with TickerProviderStateMixin {
  // Aspect ratio state ('story' = 9:16 | 'square' = 1:1)
  String _selectedRatio = 'story';

  // Theme preset state ('sunset' | 'emerald' | 'chitenge' | 'studio')
  String _selectedTheme = 'sunset';

  // Font typography state ('grotesk' | 'serif' | 'script')
  String _selectedFont = 'grotesk';

  // Audio snippet play/pause state (#previewPlayBtn)
  bool _isPreviewPlaying = false;

  // Interactive Lyric Checklist state
  final List<bool> _lyricChecked = [true, true, true, false];

  // Continuous animation controller for soundwave, soundcode, and halo ripples
  late final AnimationController _animController;

  static const String _aweahCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBE8C5_N4a5hXXJFknCkJ4o8y9IGXbMoTKxpEZmFwfs0Kgc_R7ky6xcJgmutxYmVz2SGP6fUlweevdX62OFRghvi1hDmhDLjdE-balcgv0ZmD27sBvyJWOZ8Iyjva1d3HIyOGqRNc0intd4R7W0doGKa7uoohSZ-6sRx3M-qFzIKfp-ICabI8sUU_e2ETywAdWRkDGGuIjmObbjwFjqeOY7tcTD2_w6MVa93k7bAFQ';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  List<Color> _getCanvasBackgroundColors() {
    switch (_selectedTheme) {
      case 'emerald':
        return const [
          Color(0xFF003918),
          Color(0xFF0C1811),
          Color(0xFF0C0E11),
        ];
      case 'chitenge':
        return const [
          Color(0xFF3A1A0E),
          Color(0xFF1A110D),
          Color(0xFF0C0E11),
        ];
      case 'studio':
        return const [
          Color(0xFF1E2023),
          Color(0xFF15171A),
          Color(0xFF0C0E11),
        ];
      case 'sunset':
      default:
        return const [
          Color(0xFF111317),
          Color(0xFF241710),
          Color(0xFF0C0E11),
        ];
    }
  }

  List<Color> _getAmbientGlowColors() {
    switch (_selectedTheme) {
      case 'emerald':
        return [
          DundaColors.primary.withValues(alpha: 0.30),
          DundaColors.primary.withValues(alpha: 0.10),
          DundaColors.primaryContainer.withValues(alpha: 0.20),
        ];
      case 'chitenge':
        return [
          DundaColors.secondary.withValues(alpha: 0.30),
          DundaColors.secondaryContainer.withValues(alpha: 0.20),
          DundaColors.primary.withValues(alpha: 0.15),
        ];
      case 'studio':
        return [
          DundaColors.surfaceVariant.withValues(alpha: 0.30),
          DundaColors.surfaceContainer.withValues(alpha: 0.20),
          DundaColors.surfaceVariant.withValues(alpha: 0.10),
        ];
      case 'sunset':
      default:
        return [
          DundaColors.primary.withValues(alpha: 0.20),
          DundaColors.secondaryContainer.withValues(alpha: 0.20),
          DundaColors.primary.withValues(alpha: 0.10),
        ];
    }
  }

  bool get _showChitengePattern =>
      _selectedTheme == 'sunset' || _selectedTheme == 'chitenge';

  TextStyle _getLyricLineTextStyle(Color color) {
    if (_selectedFont == 'serif') {
      return GoogleFonts.plusJakartaSans(
        fontSize: 22,
        height: 1.25,
        letterSpacing: 0.01 * 22,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.italic,
        color: color,
      );
    } else if (_selectedFont == 'script') {
      return GoogleFonts.spaceGrotesk(
        fontSize: 22,
        height: 1.25,
        letterSpacing: 0.08 * 22,
        fontWeight: FontWeight.w600,
        color: color,
      );
    } else {
      return GoogleFonts.spaceGrotesk(
        fontSize: 22,
        height: 1.25,
        letterSpacing: -0.02 * 22,
        fontWeight: FontWeight.w600,
        color: color,
      );
    }
  }

  int get _selectedLyricsCount => _lyricChecked.where((c) => c).length;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          // Main Sheet Container (mt-space-2xl bg-surface-container rounded-t-xl)
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPadding + 64, // pt-16
                bottom: bottomPadding + 40, // pb-10
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12), // rounded-t-xl
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.25),
                      blurRadius: 32,
                      spreadRadius: -4,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16, // px-gutter
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sheet Drag Handle
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 8, // pt-space-sm
                          bottom: 4, // pb-space-xs
                        ),
                        child: Center(
                          child: Container(
                            width: 40, // w-10
                            height: 4, // h-1
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 1. Ratio & Format Control Hub
                      _buildRatioControlHub(),
                      const SizedBox(height: 12), // mb-space-md

                      // 2. Hero Shareable Canvas Preview Container
                      _buildHeroCanvasPreview(),
                      const SizedBox(height: 16), // mb-space-lg

                      // 3. Audio Waveform Scrubber & Sync Console (15s WhatsApp Window)
                      _buildAudioSnippetSyncConsole(),
                      const SizedBox(height: 12), // mb-space-md

                      // 4. Studio Customization Hub: Themes & Typography
                      _buildThemeAndTypographyHub(),
                      const SizedBox(height: 12), // mb-space-md

                      // 5. Lyric Lines Selector Sheet Drawer
                      _buildLyricLinesSelectorDrawer(),
                      const SizedBox(height: 16), // mb-space-lg

                      // 6. Direct Export & WhatsApp 1-Tap Trigger Section
                      _buildDirectExportSection(),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Fixed Top Header (h-16 px-gutter z-50)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedHeader(topPadding),
          ),
        ],
      ),
    );
  }

  /// Fixed Top Header (`<header class="fixed top-0 inset-x-0 z-50...">`)
  Widget _buildFixedHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer.withValues(alpha: 0.90),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close Button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).maybePop();
                    },
                    child: Container(
                      width: 44, // w-11
                      height: 44, // h-11
                      decoration: const BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),

                  // Title
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Share Lyric Card',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(letterSpacing: -0.45),
                      ),
                    ),
                  ),

                  // Right Profile Icon Circle
                  Container(
                    width: 32, // w-8
                    height: 32, // h-8
                    decoration: const BoxDecoration(
                      color: DundaColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: DundaColors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Section 1: Ratio & Format Control Hub
  Widget _buildRatioControlHub() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4), // px-space-xs
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          // Left: Ping Dot + STUDIO EXPORT
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PingDot(
                size: 8, // w-2 h-2
                color: DundaColors.primary,
              ),
              const SizedBox(width: 4), // gap-space-xs
              Text(
                'STUDIO EXPORT',
                style: DundaTypography.labelMd(
                  color: DundaColors.secondary,
                ),
              ),
            ],
          ),

          // Right: Ratio Pill Toggle (#ratioSelector)
          Container(
            padding: const EdgeInsets.all(4), // p-1
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRatioPillButton(
                    id: 'story',
                    icon: Icons.crop_portrait_rounded,
                    label: '9:16 Story',
                  ),
                  _buildRatioPillButton(
                    id: 'square',
                    icon: Icons.crop_square_rounded,
                    label: '1:1 Square',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatioPillButton({
    required String id,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedRatio == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRatio = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 12, // px-3
          vertical: 4, // py-1
        ),
        decoration: BoxDecoration(
          color: isSelected ? DundaColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? DundaColors.onPrimary
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6), // gap-1.5
            Text(
              label,
              style: DundaTypography.labelMd(
                color: isSelected
                    ? DundaColors.onPrimary
                    : DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section 2: Hero Shareable Canvas Preview Container
  Widget _buildHeroCanvasPreview() {
    final isSquare = _selectedRatio == 'square';
    final aspectRatio = isSquare ? 1.0 : (9.0 / 16.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // py-space-xs
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320), // max-w-[320px]
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Ambient Neon Halo behind Card (#ambientGlow)
                  Positioned(
                    left: -8,
                    right: -8,
                    top: -8,
                    bottom: -8,
                    child: IgnorePointer(
                      child: ImageFiltered(
                        imageFilter:
                            ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: _getAmbientGlowColors(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // The 9:16 / 1:1 Lyric Card Canvas (#lyricCanvas)
                  Container(
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16), // rounded-2xl
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Dynamic Theme Background Gradient (#canvasBackground)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: _getCanvasBackgroundColors(),
                            ),
                          ),
                        ),

                        // Chitenge Geometric Textured Pattern (#canvasPattern)
                        if (_showChitengePattern)
                          const IgnorePointer(
                            child: Opacity(
                              opacity: 0.15,
                              child: CustomPaint(
                                painter: _ChitengeRadialPatternPainter(),
                              ),
                            ),
                          ),

                        // Soft Radial Light Cone (-top-16 -right-16 w-44 h-44 bg-primary/20 blur-3xl)
                        Positioned(
                          top: -64,
                          right: -64,
                          child: IgnorePointer(
                            child: AmbientGlowOrb(
                              width: 176,
                              height: 176,
                              color:
                                  DundaColors.primary.withValues(alpha: 0.20),
                              blurSigma: 28,
                            ),
                          ),
                        ),

                        // Card Foreground Content (p-4 = 16px)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Card Top: Metadata & Track Capsule
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                children: [
                                  // Dunda On-Air Pill
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10, // px-2.5
                                      vertical: 4, // py-1
                                    ),
                                    decoration: BoxDecoration(
                                      color: DundaColors.surfaceContainerHighest
                                          .withValues(alpha: 0.80),
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          height: 12, // h-3
                                          child: AnimatedBuilder(
                                            animation: _animController,
                                            builder: (context, _) {
                                              final t = _animController.value;
                                              return Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Container(
                                                    width: 2,
                                                    height: 6 +
                                                        6 *
                                                            (0.5 +
                                                                0.5 *
                                                                    math.sin(t *
                                                                        2 *
                                                                        math.pi)),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          DundaColors.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              9999),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Container(
                                                    width: 2,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          DundaColors.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              9999),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Container(
                                                    width: 2,
                                                    height: 6 +
                                                        6 *
                                                            (0.5 +
                                                                0.5 *
                                                                    math.cos(t *
                                                                        2 *
                                                                        math.pi)),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          DundaColors.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              9999),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 6), // gap-1.5
                                        Text(
                                          'DUNDA ON-AIR',
                                          style: DundaTypography.labelSm(
                                            color: DundaColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Song info chip
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 28, // w-7
                                        height: 28, // h-7
                                        decoration: BoxDecoration(
                                          color: DundaColors.surfaceVariant,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.network(
                                          _aweahCoverUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.music_note_rounded,
                                            size: 16,
                                            color: DundaColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8), // gap-2
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ConstrainedBox(
                                                constraints:
                                                    const BoxConstraints(
                                                        maxWidth: 90),
                                                child: Text(
                                                  'Yo Maps',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: DundaTypography
                                                          .headlineMd(
                                                    color:
                                                        DundaColors.onSurface,
                                                  ).copyWith(
                                                    fontSize: 13,
                                                    height: 1.2,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4), // gap-1
                                              const Icon(
                                                Icons.verified_rounded,
                                                size: 13,
                                                color: DundaColors.primary,
                                              ),
                                            ],
                                          ),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                maxWidth: 90),
                                            child: Text(
                                              'Aweah (Acoustic VIP)',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: DundaTypography.bodySm(
                                                color: DundaColors
                                                    .onSurfaceVariant,
                                              ).copyWith(
                                                fontSize: 10,
                                                height: 1.2,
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

                              // Card Middle: Animated Lyric Display with Subtitles (#lyricTypography)
                              Expanded(
                                child: Center(
                                  child: SingleChildScrollView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Bemba & English Pill
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8, // px-2
                                            vertical: 2, // py-0.5
                                          ),
                                          decoration: BoxDecoration(
                                            color: DundaColors.primary
                                                .withValues(alpha: 0.10),
                                            borderRadius:
                                                BorderRadius.circular(9999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.translate_rounded,
                                                size: 12,
                                                color: DundaColors.primary,
                                              ),
                                              const SizedBox(
                                                  width: 6), // gap-1.5
                                              Text(
                                                'BEMBA & ENGLISH',
                                                style: DundaTypography.labelSm(
                                                  color: DundaColors.secondary,
                                                ).copyWith(fontSize: 9),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: isSquare ? 6 : 12),

                                        // Line 1
                                        Text(
                                          '“Nalikutemenwe ukufuma ku kale,',
                                          style: _getLyricLineTextStyle(
                                            DundaColors.primary,
                                          ).copyWith(
                                            fontSize: isSquare ? 16 : 22,
                                            shadows: [
                                              Shadow(
                                                color: const Color(0xFF00E676)
                                                    .withValues(alpha: 0.40),
                                                blurRadius: 12,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '(I have loved you from long ago)',
                                          style: DundaTypography.bodySm(
                                            color: DundaColors.onSurfaceVariant,
                                          ).copyWith(
                                            fontStyle: FontStyle.italic,
                                            fontSize: isSquare ? 10 : 12,
                                          ),
                                        ),
                                        SizedBox(height: isSquare ? 6 : 10),

                                        // Line 2
                                        Text(
                                          'Mutima wandi uli na iwe weka,',
                                          style: _getLyricLineTextStyle(
                                            DundaColors.onSurface,
                                          ).copyWith(
                                            fontSize: isSquare ? 16 : 22,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '(My heart belongs to you alone)',
                                          style: DundaTypography.bodySm(
                                            color: DundaColors.onSurfaceVariant,
                                          ).copyWith(
                                            fontStyle: FontStyle.italic,
                                            fontSize: isSquare ? 10 : 12,
                                          ),
                                        ),
                                        SizedBox(height: isSquare ? 6 : 10),

                                        // Line 3
                                        Text(
                                          "Aweah, aweah baby don't cry...”",
                                          style: _getLyricLineTextStyle(
                                            DundaColors.secondaryContainer,
                                          ).copyWith(
                                            fontSize: isSquare ? 16 : 22,
                                            shadows: [
                                              Shadow(
                                                color: const Color(0xFFFD6C00)
                                                    .withValues(alpha: 0.30),
                                                blurRadius: 12,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Card Bottom: Dunda SoundCode & Verification Stamp
                              Container(
                                padding: const EdgeInsets.only(top: 8), // pt-2
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(12),
                                  ),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      DundaColors.surfaceContainerLowest
                                          .withValues(alpha: 0.90),
                                      DundaColors.surfaceContainerLowest
                                          .withValues(alpha: 0.40),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Audio Wave SoundCode Bar
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10, // px-2.5
                                            vertical: 6, // py-1.5
                                          ),
                                          decoration: BoxDecoration(
                                            color: DundaColors
                                                .surfaceContainerHigh
                                                .withValues(alpha: 0.90),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _buildAnimatedSoundCodeBars(),
                                              const SizedBox(width: 4), // ml-1
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'DUNDA SOUNDCODE',
                                                    style:
                                                        DundaTypography.labelSm(
                                                      color:
                                                          DundaColors.onSurface,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ).copyWith(fontSize: 8),
                                                  ),
                                                  Text(
                                                    'Free Stream • No Data Pass',
                                                    style:
                                                        DundaTypography.bodySm(
                                                      color:
                                                          DundaColors.secondary,
                                                    ).copyWith(
                                                      fontSize: 7,
                                                      height: 1.2,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Artist Stamp / Signature Badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8, // px-2
                                            vertical: 4, // py-1
                                          ),
                                          decoration: BoxDecoration(
                                            color: DundaColors
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.60),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.verified_user_outlined,
                                                size: 13,
                                                color: DundaColors.secondary,
                                              ),
                                              const SizedBox(
                                                  width: 6), // gap-1.5
                                              Text(
                                                'OLAR VIP STAMP',
                                                style: DundaTypography.labelSm(
                                                  color: DundaColors.secondary,
                                                  letterSpacing: -0.2,
                                                ).copyWith(fontSize: 9),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    ),
                                    const SizedBox(height: 10), // gap-2.5
                                    Text(
                                      'Hold camera to scan audio on WhatsApp Status • dunda.fm/maps',
                                      textAlign: TextAlign.center,
                                      style: DundaTypography.bodySm(
                                        color: DundaColors.outline,
                                      ).copyWith(fontSize: 9),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildAnimatedSoundCodeBars() {
    const baseHeights = <double>[8, 16, 6, 14, 8, 16, 10, 4, 12];
    const delays = <double>[
      0.05,
      0.25,
      0.40,
      0.15,
      0.50,
      0.20,
      0.35,
      0.60,
      0.10
    ];

    return SizedBox(
      height: 16, // h-4
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) {
          final t = _animController.value;
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (int i = 0; i < baseHeights.length; i++) ...[
                if (i > 0) const SizedBox(width: 2), // gap-0.5
                Builder(
                  builder: (context) {
                    final phase = (t * 2 + delays[i]) * math.pi;
                    final scale =
                        0.4 + 0.75 * (0.5 + 0.5 * math.sin(phase)); // 0.4..1.15
                    final h = (baseHeights[i] * scale).clamp(2.0, 16.0);
                    final isAmber = i >= 5 && i <= 7;
                    return Container(
                      width: 2, // w-[2px]
                      height: h,
                      decoration: BoxDecoration(
                        color: isAmber
                            ? DundaColors.secondaryContainer
                            : DundaColors.primary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Section 3: Audio Waveform Scrubber & Sync Console (15s WhatsApp Window)
  Widget _buildAudioSnippetSyncConsole() {
    const staticLeftHeights = <double>[12, 16, 8, 24, 16, 28];
    const activeMiddleHeights = <double>[
      32,
      24,
      40,
      28,
      36,
      20,
      32,
      40,
      28,
      20
    ];
    const staticRightHeights = <double>[16, 24, 12, 20];

    return Container(
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                  // Play Button with Halo Ripple (#previewPlayBtn)
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Halo ripple 1 & 2
                        AnimatedBuilder(
                          animation: _animController,
                          builder: (context, _) {
                            final t1 = _animController.value;
                            final t2 = (_animController.value + 0.35) % 1.0;
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: 0.92 + 0.58 * t1,
                                  child: Opacity(
                                    opacity: (0.8 * (1.0 - t1)).clamp(0.0, 1.0),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: DundaColors.primary
                                            .withValues(alpha: 0.40),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: 0.92 + 0.58 * t2,
                                  child: Opacity(
                                    opacity: (0.8 * (1.0 - t2)).clamp(0.0, 1.0),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: DundaColors.primary
                                            .withValues(alpha: 0.20),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        PressableScaleButton(
                          pressedScale: 0.95,
                          onTap: () {
                            setState(() {
                              _isPreviewPlaying = !_isPreviewPlaying;
                            });
                          },
                          child: Container(
                            width: 32, // w-8
                            height: 32, // h-8
                            decoration: BoxDecoration(
                              color: DundaColors.primary,
                              shape: BoxShape.circle,
                              border: _isPreviewPlaying
                                  ? Border.all(
                                      color: DundaColors.primaryContainer,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              _isPreviewPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18,
                              color: DundaColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8), // gap-2
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pick Song Clip',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontSize: 13),
                        ),
                        RichText(
                          text: TextSpan(
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontSize: 11),
                            children: [
                              const TextSpan(text: 'WhatsApp Status length: '),
                              TextSpan(
                                text: '15 seconds',
                                style: DundaTypography.bodySm(
                                  color: DundaColors.secondary,
                                ).copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, // px-2
                  vertical: 2, // py-0.5
                ),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '01:14 — 01:29',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // mb-2

          // Visual Interactive Waveform (h-11 = 44px)
          Container(
            height: 44, // h-11
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return Stack(
                  children: [
                    // Active 15s Highlight Window (left-[30%] w-[42%])
                    Positioned(
                      left: w * 0.30,
                      width: w * 0.42,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: DundaColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Positioned(
                      left: w * 0.30,
                      width: 2,
                      top: 0,
                      bottom: 0,
                      child: Container(color: DundaColors.primary),
                    ),
                    Positioned(
                      left: w * 0.72,
                      width: 2,
                      top: 0,
                      bottom: 0,
                      child: Container(color: DundaColors.primary),
                    ),

                    // Waveform Bars
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, // p-1.5 + px-1
                        vertical: 6,
                      ),
                      child: AnimatedBuilder(
                        animation: _animController,
                        builder: (context, _) {
                          final t = _animController.value;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Left 6 static bars
                              for (final h in staticLeftHeights)
                                Opacity(
                                  opacity: 0.70,
                                  child: Container(
                                    width: 3,
                                    height: h,
                                    decoration: BoxDecoration(
                                      color: DundaColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                  ),
                                ),

                              // Middle 10 animated active bars
                              for (int i = 0;
                                  i < activeMiddleHeights.length;
                                  i++)
                                Builder(
                                  builder: (context) {
                                    final phase = (t * 2 + i * 0.18) * math.pi;
                                    final scale = 0.35 +
                                        0.73 *
                                            (0.5 + 0.5 * math.sin(phase));
                                    final barH = (activeMiddleHeights[i] *
                                            scale)
                                        .clamp(4.0, 32.0);
                                    final isBright =
                                        i == 2 || i == 4 || i == 6;
                                    return Container(
                                      width: 3,
                                      height: barH,
                                      decoration: BoxDecoration(
                                        color: isBright
                                            ? DundaColors.primaryContainer
                                            : DundaColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(9999),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF00E676)
                                                .withValues(alpha: 0.55),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),

                              // Right 4 static bars
                              for (final h in staticRightHeights)
                                Opacity(
                                  opacity: 0.70,
                                  child: Container(
                                    width: 3,
                                    height: h,
                                    decoration: BoxDecoration(
                                      color: DundaColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8), // mt-2

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                  const Icon(
                    Icons.equalizer_rounded,
                    size: 13,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 4), // gap-1
                  Flexible(
                    child: Text(
                      'Clear, crisp sound',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ).copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
              ),
              const SizedBox(width: 8),
              Text(
                'Chorus Hook Selected',
                style: DundaTypography.bodySm(
                  color: DundaColors.outline,
                ).copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section 4: Studio Customization Hub: Themes & Typography
  Widget _buildThemeAndTypographyHub() {
    return Container(
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                  const Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 6), // gap-1.5
                  Flexible(
                    child: Text(
                      'Card Visual Theme',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              ),
              const SizedBox(width: 8),
              Text(
                '4 PRESETS',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // space-y-3

          // 2x2 Theme Swatches Grid (#themePresets)
          Row(
            children: [
              Expanded(
                child: _buildThemePresetCard(
                  id: 'sunset',
                  title: 'Golden Sunset',
                  subtitle: 'Amber & Dusk',
                  swatchColors: const [
                    Color(0xFFFD6C00),
                    Color(0xFF930005),
                    Color(0xFF111317),
                  ],
                ),
              ),
              const SizedBox(width: 8), // gap-2
              Expanded(
                child: _buildThemePresetCard(
                  id: 'emerald',
                  title: 'Emerald Neon',
                  subtitle: 'Obsidian & Glow',
                  swatchColors: const [
                    Color(0xFF00E676),
                    Color(0xFF003918),
                    Color(0xFF0C0E11),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // gap-2
          Row(
            children: [
              Expanded(
                child: _buildThemePresetCard(
                  id: 'chitenge',
                  title: 'Chitenge Flow',
                  subtitle: 'Geometric Pulse',
                  swatchColors: const [
                    Color(0xFFFFB692),
                    Color(0xFF562000),
                    Color(0xFF1A1C1F),
                  ],
                  swatchIcon: Icons.grid_goldenratio_rounded,
                ),
              ),
              const SizedBox(width: 8), // gap-2
              Expanded(
                child: _buildThemePresetCard(
                  id: 'studio',
                  title: 'Studio Minimal',
                  subtitle: 'Clean Dark Glass',
                  swatchColors: const [
                    Color(0xFF333538),
                    Color(0xFF1A1C1F),
                    Color(0xFF0C0E11),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // space-y-3 + pt-2

          // Typography Styles (#fontSelector)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Text Style',
                style: DundaTypography.titleSm(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(fontSize: 12),
              ),
              Text(
                _selectedFont == 'serif'
                    ? 'Poetic Serif'
                    : (_selectedFont == 'script'
                        ? 'Neon Track'
                        : 'Grotesk Bold'),
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                ).copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8), // mb-2
          Row(
            children: [
              Expanded(
                child: _buildFontButton(
                  id: 'grotesk',
                  label: 'Grotesk Bold',
                  isItalic: false,
                  isWideTracking: false,
                ),
              ),
              const SizedBox(width: 8), // gap-2
              Expanded(
                child: _buildFontButton(
                  id: 'serif',
                  label: 'Poetic Serif',
                  isItalic: true,
                  isWideTracking: false,
                ),
              ),
              const SizedBox(width: 8), // gap-2
              Expanded(
                child: _buildFontButton(
                  id: 'script',
                  label: 'Neon Track',
                  isItalic: false,
                  isWideTracking: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemePresetCard({
    required String id,
    required String title,
    required String subtitle,
    required List<Color> swatchColors,
    IconData? swatchIcon,
  }) {
    final isSelected = _selectedTheme == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTheme = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10), // p-2.5
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.surfaceContainerHigh
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12), // rounded-xl
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  width: 28, // w-7
                  height: 28, // h-7
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: swatchColors,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: swatchIcon != null
                      ? Icon(
                          swatchIcon,
                          size: 14,
                          color: DundaColors.onSecondary,
                        )
                      : null,
                ),
                const SizedBox(width: 10), // gap-2.5
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                        ).copyWith(fontSize: 13),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: DundaColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFontButton({
    required String id,
    required String label,
    required bool isItalic,
    required bool isWideTracking,
  }) {
    final isSelected = _selectedFont == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFont = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          vertical: 6, // py-1.5
          horizontal: 8, // px-2
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.surfaceContainerHigh
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: DundaTypography.labelMd(
            color:
                isSelected ? DundaColors.primary : DundaColors.onSurfaceVariant,
          ).copyWith(
            fontSize: 11,
            fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
            letterSpacing: isWideTracking ? 0.9 : 0,
          ),
        ),
      ),
    );
  }

  /// Section 5: Lyric Lines Selector Sheet Drawer
  Widget _buildLyricLinesSelectorDrawer() {
    const lines = [
      (
        '“Nalikutemenwe ukufuma ku kale”',
        'I have loved you from long ago',
      ),
      (
        '“Mutima wandi uli na iwe weka”',
        'My heart belongs to you alone',
      ),
      (
        "“Aweah, aweah baby don't cry...”",
        "Don't shed no tears tonight",
      ),
      (
        '“Ulingile iwe wine weka muli ine”',
        'You fit right into my soul',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Lyrics (Max 4 Lines)',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ),
                    ),
                    Text(
                      'Tap lines to add or remove from story card',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, // px-2
                  vertical: 2, // py-0.5
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '$_selectedLyricsCount/4 Selected',
                  style: DundaTypography.labelMd(
                    color: DundaColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // mb-2.5

          for (int i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: 8), // space-y-2
            GestureDetector(
              onTap: () {
                setState(() {
                  _lyricChecked[i] = !_lyricChecked[i];
                });
              },
              child: Opacity(
                opacity: _lyricChecked[i] ? 1.0 : 0.70,
                child: Container(
                  padding: const EdgeInsets.all(10), // p-2.5
                  decoration: BoxDecoration(
                    color: _lyricChecked[i]
                        ? DundaColors.surfaceContainerHigh
                        : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Container(
                          width: 16, // w-4
                          height: 16, // h-4
                          decoration: BoxDecoration(
                            color: _lyricChecked[i]
                                ? DundaColors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _lyricChecked[i]
                                  ? DundaColors.primaryContainer
                                  : DundaColors.outline,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: _lyricChecked[i]
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: DundaColors.onPrimary,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12), // gap-3
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lines[i].$1,
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                                fontWeight: _lyricChecked[i]
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ).copyWith(fontSize: 13),
                            ),
                            Text(
                              lines[i].$2,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ).copyWith(
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Section 6: Direct Export & WhatsApp 1-Tap Trigger Section
  Widget _buildDirectExportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Big WhatsApp Status Call to Action Button (#shareWhatsAppBtn)
        PressableScaleButton(
          pressedScale: 0.98,
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(16), // p-4
            decoration: BoxDecoration(
              color: const Color(0xFF25D366),
              borderRadius: BorderRadius.circular(16), // rounded-2xl
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF25D366).withValues(alpha: 0.40),
                  blurRadius: 32,
                  spreadRadius: -4,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 48, // w-12
                        height: 48, // h-12
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const SizedBox(
                          width: 24, // w-6
                          height: 24, // h-6
                          child: CustomPaint(
                            painter: _WhatsAppLogoPainter(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12), // gap-3
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Share to WhatsApp Status',
                              style: DundaTypography.headlineMd(
                                color: Colors.white,
                              ).copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              'Share Video & Song Link',
                              style: DundaTypography.bodySm(
                                color: Colors.white.withValues(alpha: 0.90),
                              ).copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-3
                    vertical: 6, // py-1.5
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'POST',
                        style: DundaTypography.labelMd(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4), // gap-1
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12), // space-y-space-md

        // Quick Alternate Share Row
        Text(
          'OR SHARE TO OTHER FEEDS',
          textAlign: TextAlign.center,
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
          ).copyWith(fontSize: 10),
        ),
        const SizedBox(height: 10), // mb-2.5
        Row(
          children: [
            Expanded(
              child: _buildShareFeedItem(
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: DundaColors.primary,
                label: 'Chats',
              ),
            ),
            const SizedBox(width: 8), // gap-2
            Expanded(
              child: _buildShareFeedItem(
                icon: Icons.camera_alt_outlined,
                iconColor: DundaColors.secondary,
                label: 'IG Story',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildShareFeedItem(
                icon: Icons.public_rounded,
                iconColor: DundaColors.outline,
                label: 'Facebook',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildShareFeedItem(
                icon: Icons.download_rounded,
                iconColor: DundaColors.primaryFixed,
                label: 'Save MP4',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildShareFeedItem(
                icon: Icons.link_rounded,
                iconColor: DundaColors.onSurface,
                label: 'Copy',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // space-y-space-md

        // Data Saver and Format Footnote
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: 8, // py-2
            horizontal: 12, // px-3
          ),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8), // rounded-lg
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 15,
                color: DundaColors.primary,
              ),
              const SizedBox(width: 8), // gap-2
              Flexible(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 11),
                    children: [
                      const TextSpan(text: 'Export: '),
                      TextSpan(
                        text: 'Clear HD Video',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' • Small '),
                      TextSpan(
                        text: '1.2 MB',
                        style: DundaTypography.bodySm(
                          color: DundaColors.secondary,
                        ).copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' (Free to share)'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShareFeedItem({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(8), // p-2
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12), // rounded-xl
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, // w-10
              height: 40, // h-10
              decoration: const BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 6), // gap-1.5
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurface,
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the Chitenge Geometric Radial Dot Pattern (`16x16` grid with `#75ff9e` and `#fd6c00`).
class _ChitengeRadialPatternPainter extends CustomPainter {
  const _ChitengeRadialPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final emeraldPaint = Paint()..color = const Color(0xFF75FF9E);
    final amberPaint = Paint()..color = const Color(0xFFFD6C00);
    const step = 16.0;

    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.0, emeraldPaint);
        canvas.drawCircle(Offset(x + 8, y + 8), 1.0, amberPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints the exact WhatsApp SVG vector icon inside the `#shareWhatsAppBtn`.
class _WhatsAppLogoPainter extends CustomPainter {
  const _WhatsAppLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Outer speech bubble + inner phone handset
    final outer = Path()
      ..moveTo(12.031, 2)
      ..cubicTo(6.504, 2, 2, 6.502, 2, 12.027)
      ..cubicTo(2, 13.957, 2.55, 15.781, 3.528, 17.34)
      ..lineTo(2, 22)
      ..lineTo(6.821, 20.497)
      ..cubicTo(8.38, 21.45, 10.18, 21.985, 12.031, 21.985)
      ..cubicTo(17.555, 21.985, 22.058, 17.483, 22.058, 11.957)
      ..cubicTo(22.058, 6.43, 17.555, 2, 12.031, 2)
      ..close();

    final innerCutout = Path()
      ..addOval(Rect.fromCircle(center: const Offset(12.03, 12.0), radius: 8.3));

    final ring = Path.combine(PathOperation.difference, outer, innerCutout);
    canvas.drawPath(ring, paint);

    // Handset curve inside
    final phone = Path()
      ..moveTo(8.5, 7.5)
      ..cubicTo(8.0, 7.5, 7.3, 8.3, 7.3, 9.5)
      ..cubicTo(7.3, 11.8, 10.2, 15.2, 13.5, 16.3)
      ..cubicTo(15.0, 16.8, 16.5, 16.1, 16.8, 15.0)
      ..cubicTo(17.0, 14.3, 15.5, 13.6, 14.8, 13.4)
      ..cubicTo(14.3, 13.3, 13.9, 14.2, 13.5, 14.3)
      ..cubicTo(12.4, 13.9, 10.5, 12.3, 9.9, 11.1)
      ..cubicTo(10.0, 10.7, 10.6, 10.2, 10.4, 9.6)
      ..cubicTo(10.2, 8.9, 9.5, 7.5, 8.5, 7.5)
      ..close();
    canvas.drawPath(phone, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
