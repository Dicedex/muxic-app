import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

enum _Step2SaveState { idle, saving, saved }

/// Screen 16: Dunda — Setup Step 2/3 ("Listen Non-Stop in Any Minibus") Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_blank code.
class DundaCommuteStep2Screen extends StatefulWidget {
  const DundaCommuteStep2Screen({super.key});

  @override
  State<DundaCommuteStep2Screen> createState() =>
      _DundaCommuteStep2ScreenState();
}

class _DundaCommuteStep2ScreenState extends State<DundaCommuteStep2Screen>
    with SingleTickerProviderStateMixin {
  String _selectedProfile = 'ultra'; // 'ultra' | 'studio'
  bool _boostActive = true; // #toggle-cabin-boost
  bool _isSkipping = false; // #btn-skip -> 'Skipping...'
  bool _isBackDimmed = false; // #btn-back -> 'opacity-50'
  _Step2SaveState _saveState = _Step2SaveState.idle;

  bool _isSkipHovered = false;
  bool _isStudioCardHovered = false;
  bool _isUltraCardHovered = false;
  bool _isContinueHovered = false;
  bool _isContinuePressed = false;

  Timer? _saveTimer;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  void _setProfile(String profile) {
    setState(() {
      _selectedProfile = profile;
    });
    DundaStateController.instance.setCellularStreamingQuality(
      profile == 'ultra' ? 'saver' : 'studio',
    );
  }

  void _toggleCabinBoost() {
    setState(() {
      _boostActive = !_boostActive;
    });
  }

  void _handleContinue() {
    if (_saveState == _Step2SaveState.saved) {
      Navigator.of(context).pushNamed('/onboarding-step3');
      return;
    }
    if (_saveState == _Step2SaveState.saving) return;

    setState(() {
      _saveState = _Step2SaveState.saving;
    });
    _spinController.repeat();

    _saveTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _spinController.stop();
      setState(() {
        _saveState = _Step2SaveState.saved;
      });
      _saveTimer = Timer(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        Navigator.of(context).pushNamed('/onboarding-step3');
      });
    });
  }

  void _handleSkip() {
    setState(() {
      _isSkipping = true;
    });
    Navigator.of(context).pushNamed('/onboarding-step3');
  }

  void _handleBack() {
    setState(() {
      _isBackDimmed = true;
    });
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/onboarding-step1');
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(
          left: 16, // px-gutter
          right: 16,
          top: topPadding,
          bottom: bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Step Bar & Navigation Controls
            _buildTopStepHeader(),
            const SizedBox(height: 24), // space-y-space-xl

            // 2. Header Hero Section with Minibus Narrative
            _buildHeroNarrativeSection(),
            const SizedBox(height: 24), // space-y-space-xl

            // 3. Interactive Preferences Stack
            _buildInteractivePreferencesStack(),
            const SizedBox(height: 24), // space-y-space-xl

            // 4. Bottom Sticky Action & Progression Section
            _buildFooterActionSection(),
          ],
        ),
      ),
    );
  }

  /// 1. Top Step Bar & Navigation Controls
  Widget _buildTopStepHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 4), // pt-space-xs
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button (`#btn-back`)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: _isBackDimmed ? 0.50 : 1.0,
                child: PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: _handleBack,
                  child: Container(
                    width: 40, // w-10
                    height: 40, // h-10
                    decoration: const BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: DundaColors.onSurface,
                    ),
                  ),
                ),
              ),

              // Center Step Label (`Setup Step 2/3`)
              Text(
                'SETUP STEP 2/3',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                  letterSpacing: 0.10 * 10, // tracking-widest
                ),
              ),

              // Skip Button (`#btn-skip`)
              MouseRegion(
                onEnter: (_) => setState(() => _isSkipHovered = true),
                onExit: (_) => setState(() => _isSkipHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _handleSkip,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, // px-space-md
                      vertical: 4, // py-1
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      _isSkipping ? 'Skipping...' : 'Skip',
                      style: DundaTypography.labelMd(
                        color: _isSkipHovered
                            ? DundaColors.onSurface
                            : DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Segmented Multi-pill Progress Bar (`grid grid-cols-3 gap-space-xs`)
          Row(
            children: [
              // Step 1 Complete
              Expanded(
                child: Container(
                  height: 6, // h-1.5
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs
              // Step 2 Active (Neon Glow)
              Expanded(
                child: Container(
                  height: 6, // h-1.5
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withValues(alpha: 0.70),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs
              // Step 3 Inactive
              Expanded(
                child: Container(
                  height: 6, // h-1.5
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 2. Header Hero Section with Minibus Narrative
  Widget _buildHeroNarrativeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4, // gap-space-xs
          runSpacing: 4,
          children: [
            // Pill 1: Commuter Experience Setup
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8, // px-2
                vertical: 2, // py-0.5
              ),
              decoration: BoxDecoration(
                color: DundaColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Step2PulseBar(
                    width: 6, // w-1.5
                    height: 6, // h-1.5
                    color: DundaColors.primary,
                    isCircle: true,
                  ),
                  const SizedBox(width: 4), // mr-1
                  Flexible(
                    child: Text(
                      'TRANSIT SETUP',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        letterSpacing: 0.05 * 10, // tracking-wider
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pill 2: Lusaka Transit Mode
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8, // px-2
                vertical: 2, // py-0.5
              ),
              decoration: BoxDecoration(
                color: DundaColors.secondaryContainer.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                'Transit Mode',
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4), // space-y-space-xs
        Text(
          'Listen Non-Stop in Any Minibus 🚐',
          style: DundaTypography.headlineXl(
            color: DundaColors.onSurface,
          ),
        ),
        const SizedBox(height: 4), // space-y-space-xs
        Text(
          'Tune Dunda for smooth rides through heavy traffic, weak signal areas, and low-data trips.',
          style: DundaTypography.bodyMd(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// 3. Interactive Preferences Stack
  Widget _buildInteractivePreferencesStack() {
    final isUltraSelected = _selectedProfile == 'ultra';
    final isStudioSelected = _selectedProfile == 'studio';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Setting 1: Streaming Data Profile (Radio Group)
        Row(
          children: [
            const Icon(
              Icons.equalizer_rounded,
              size: 20,
              color: DundaColors.primary,
            ),
            const SizedBox(width: 6), // gap-1.5
            Expanded(
              child: Text(
                'Data & Sound Quality',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8), // space-y-space-sm

        // Card A: Ultra-Lite Saver (48kbps) (`#option-ultra`)
        MouseRegion(
          onEnter: (_) => setState(() => _isUltraCardHovered = true),
          onExit: (_) => setState(() => _isUltraCardHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => _setProfile('ultra'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16), // p-space-lg
              decoration: BoxDecoration(
                color: isUltraSelected
                    ? DundaColors.surfaceContainerHigh
                    : (_isUltraCardHovered
                        ? DundaColors.surfaceContainer
                        : DundaColors.surfaceContainerLow),
                borderRadius: BorderRadius.circular(12), // rounded-xl
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isUltraSelected ? 0.25 : 0.12,
                    ),
                    blurRadius: isUltraSelected ? 8 : 4,
                    offset: Offset(0, isUltraSelected ? 3 : 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 24, // w-6
                              height: 24, // h-6
                              decoration: const BoxDecoration(
                                color: DundaColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: DundaColors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 8), // gap-space-sm
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Data Saver',
                                    style: DundaTypography.titleSm(
                                      color: DundaColors.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2), // mt-0.5
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6, // px-1.5
                                      vertical: 2, // py-0.5
                                    ),
                                    decoration: BoxDecoration(
                                      color: DundaColors.primary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'RECOMMENDED • 70% LESS DATA',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.secondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.bolt_rounded,
                        size: 20,
                        color: DundaColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // mt-space-sm
                  Padding(
                    padding: const EdgeInsets.only(left: 32), // pl-8
                    child: Text(
                      'Clear music that plays smoothly without pausing, even when signal is weak.',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16), // mt-space-md + pt-space-xs
                  Padding(
                    padding: const EdgeInsets.only(left: 32), // pl-8
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.speed_rounded,
                              size: 14,
                              color: DundaColors.primary,
                            ),
                            const SizedBox(width: 4), // gap-1
                            Text(
                              '~22MB / hour',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cached_rounded,
                              size: 14,
                              color: DundaColors.secondary,
                            ),
                            const SizedBox(width: 4), // gap-1
                            Text(
                              'Plays right away',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8), // space-y-space-sm

        // Card B: Studio High-Def (320kbps) (`#option-studio`)
        MouseRegion(
          onEnter: (_) => setState(() => _isStudioCardHovered = true),
          onExit: (_) => setState(() => _isStudioCardHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => _setProfile('studio'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16), // p-space-lg
              decoration: BoxDecoration(
                color: isStudioSelected
                    ? DundaColors.surfaceContainerHigh
                    : (_isStudioCardHovered
                        ? DundaColors.surfaceContainer
                        : DundaColors.surfaceContainerLow),
                borderRadius: BorderRadius.circular(12), // rounded-xl
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isStudioSelected ? 0.25 : 0.12,
                    ),
                    blurRadius: isStudioSelected ? 8 : 4,
                    offset: Offset(0, isStudioSelected ? 3 : 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 24, // w-6
                              height: 24, // h-6
                              decoration: BoxDecoration(
                                color: isStudioSelected
                                    ? DundaColors.primaryContainer
                                    : DundaColors.surfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: isStudioSelected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: DundaColors.onPrimaryContainer,
                                    )
                                  : const SizedBox(width: 8, height: 8),
                            ),
                            const SizedBox(width: 8), // gap-space-sm
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Best Sound (HD)',
                                    style: DundaTypography.titleSm(
                                      color: DundaColors.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2), // mt-0.5
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6, // px-1.5
                                      vertical: 2, // py-0.5
                                    ),
                                    decoration: BoxDecoration(
                                      color: DundaColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'WI-FI & UNLIMITED DATA',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.headphones_rounded,
                        size: 20,
                        color: DundaColors.outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // mt-space-sm
                  Padding(
                    padding: const EdgeInsets.only(left: 32), // pl-8
                    child: Text(
                      'Rich, clear studio sound. Best for headphones, speakers, and home Wi-Fi.',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16), // mt-space-md + pt-space-xs
                  Padding(
                    padding: const EdgeInsets.only(left: 32), // pl-8
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.speed_rounded,
                          size: 14,
                          color: DundaColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4), // gap-1
                        Text(
                          '~145MB / hour',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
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
        const SizedBox(height: 16), // space-y-space-lg

        // Setting 2: Minibus Cabin Audio Boost (Tactile Toggle Card)
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40, // w-10
                          height: 40, // h-10
                          decoration: BoxDecoration(
                            color: DundaColors.secondaryContainer
                                .withValues(alpha: 0.20),
                            borderRadius:
                                BorderRadius.circular(12), // rounded-xl
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.speaker_group_outlined,
                            size: 24,
                            color: DundaColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vehicle Bass & Clarity Boost',
                                style: DundaTypography.titleSm(
                                  color: DundaColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'CLEAR VOICE & BASS',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Interactive iOS/Hardware Toggle (`#toggle-cabin-boost`)
                  GestureDetector(
                    onTap: _toggleCabinBoost,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48, // w-12
                      height: 28, // h-7
                      padding: const EdgeInsets.all(2), // p-0.5
                      decoration: BoxDecoration(
                        color: _boostActive
                            ? DundaColors.primaryContainer
                            : DundaColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 200),
                        alignment: _boostActive
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 24, // w-6
                          height: 24, // h-6
                          decoration: BoxDecoration(
                            color: _boostActive
                                ? DundaColors.onPrimaryContainer
                                : DundaColors.onSurfaceVariant,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12), // space-y-space-sm + pt-space-xs
              Text(
                'Makes bass and voices clearer so you can hear every song over busy traffic and engine noise.',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12), // space-y-space-sm + pt-space-xs

              // Dynamic EQ Visualizer Micro-Graphic
              SizedBox(
                height: 24, // h-6
                child: Row(
                  children: [
                    const _Step2PulseBar(
                      width: 6, // w-1.5
                      height: 12, // h-3
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 6), // gap-1.5
                    _buildStaticEqBar(20, DundaColors.primary), // h-5
                    const SizedBox(width: 6),
                    const _Step2PulseBar(
                      width: 6,
                      height: 24, // h-6
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    _buildStaticEqBar(16, DundaColors.primary), // h-4
                    const SizedBox(width: 6),
                    _buildStaticEqBar(20, DundaColors.primary), // h-5
                    const SizedBox(width: 6),
                    _buildStaticEqBar(16, DundaColors.secondary), // h-4
                    const SizedBox(width: 6),
                    const _Step2PulseBar(
                      width: 6,
                      height: 12, // h-3
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 8), // ml-2
                    Flexible(
                      child: Text(
                        'Bass & Voice Boost On',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16), // space-y-space-lg

        // Setting 3: Smart Offline Vault & SD Card Selector
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40, // w-10
                          height: 40, // h-10
                          decoration: BoxDecoration(
                            color: DundaColors.primary.withValues(alpha: 0.10),
                            borderRadius:
                                BorderRadius.circular(12), // rounded-xl
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.sd_card_outlined,
                            size: 22,
                            color: DundaColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Save directly to Micro-SD',
                                style: DundaTypography.titleSm(
                                  color: DundaColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'SAVES PHONE SPACE',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 20,
                    color: DundaColors.primaryFixedDim,
                  ),
                ],
              ),
              const SizedBox(height: 12), // space-y-space-md

              // Hardware Detection Chip & Visual Progress
              Container(
                padding: const EdgeInsets.all(12), // p-space-md
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8), // rounded-lg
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
                              const Icon(
                                Icons.sd_storage_outlined,
                                size: 16,
                                color: DundaColors.secondary,
                              ),
                              const SizedBox(width: 4), // gap-1
                              Flexible(
                                child: Text(
                                  'SanDisk 32GB SD Card',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelMd(
                                    color: DundaColors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '14.2 GB Free',
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6), // space-y-space-xs

                    // Micro storage bar (45% primary + 10% secondary + 45% surface-variant)
                    Container(
                      height: 8, // h-2
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 45,
                            child: Container(color: DundaColors.primary),
                          ),
                          Expanded(
                            flex: 10,
                            child: Container(color: DundaColors.secondary),
                          ),
                          Expanded(
                            flex: 45,
                            child: Container(color: DundaColors.surfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6), // space-y-space-xs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Dunda Mixes (6.4GB)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Available (14.2GB)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12), // space-y-space-md
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.wifi_protected_setup_rounded,
                      size: 16,
                      color: DundaColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                        children: [
                          const TextSpan(text: 'Auto-saves the daily '),
                          TextSpan(
                            text: 'Top 20 Commute Hits',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w500),
                          ),
                          const TextSpan(
                            text:
                                ' silently overnight whenever your phone is connected to Wi-Fi.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16), // space-y-space-lg

        // Carrier Network Zero-Rating Trust Badge
        Container(
          padding: const EdgeInsets.all(12), // p-space-md
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 22,
                color: DundaColors.secondary,
              ),
              const SizedBox(width: 8), // gap-space-sm
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(height: 1.375), // leading-snug
                    children: [
                      const TextSpan(
                        text: 'Works without eating your extra airtime on ',
                      ),
                      TextSpan(
                        text: 'Airtel',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.375,
                        ),
                      ),
                      const TextSpan(text: ', '),
                      TextSpan(
                        text: 'MTN',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.375,
                        ),
                      ),
                      const TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Zamtel',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.375,
                        ),
                      ),
                      const TextSpan(text: '.'),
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

  Widget _buildStaticEqBar(double height, Color color) {
    return Container(
      width: 6, // w-1.5
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9999),
      ),
    );
  }

  /// 4. Bottom Sticky Action & Progression Section
  Widget _buildFooterActionSection() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 12, // pt-space-md
        bottom: 16, // pb-space-lg
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main Continue Action Pill (`#btn-submit-step`)
          MouseRegion(
            onEnter: (_) => setState(() => _isContinueHovered = true),
            onExit: (_) => setState(() => _isContinueHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isContinuePressed = true),
              onTapUp: (_) => setState(() => _isContinuePressed = false),
              onTapCancel: () => setState(() => _isContinuePressed = false),
              onTap: _handleContinue,
              child: AnimatedScale(
                scale: _isContinuePressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  height: 56, // h-14
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_saveState == _Step2SaveState.saving) ...[
                        RotationTransition(
                          turns: _spinController,
                          child: const Icon(
                            Icons.sync_rounded,
                            size: 20,
                            color: DundaColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 8), // gap-2
                        Flexible(
                          child: Text(
                            'Saving profile...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ] else if (_saveState == _Step2SaveState.saved) ...[
                        const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: DundaColors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8), // gap-2
                        Flexible(
                          child: Text(
                            'Saved! Loading Step 3...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ] else ...[
                        Flexible(
                          child: Text(
                            'Save & Continue',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8), // gap-2
                        AnimatedSlide(
                          offset: _isContinueHovered
                              ? const Offset(0.2, 0)
                              : Offset.zero,
                          duration: const Duration(milliseconds: 150),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                            color: DundaColors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Persistent Helper Clarification Indicator
          Text(
            'Step 2 of 3 • Works on Any Network',
            textAlign: TextAlign.center,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4), // space-y-1
          Text(
            'You can change these anytime in Settings.',
            textAlign: TextAlign.center,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Step2PulseBar extends StatefulWidget {
  final double width;
  final double height;
  final Color color;
  final bool isCircle;

  const _Step2PulseBar({
    required this.width,
    required this.height,
    required this.color,
    this.isCircle = false,
  });

  @override
  State<_Step2PulseBar> createState() => _Step2PulseBarState();
}

class _Step2PulseBarState extends State<_Step2PulseBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
      lowerBound: 0.4,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: widget.color,
          shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: widget.isCircle ? null : BorderRadius.circular(9999),
        ),
      ),
    );
  }
}
