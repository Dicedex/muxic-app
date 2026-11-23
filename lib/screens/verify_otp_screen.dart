import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 18: Dunda — Verify Your Number (OTP & Listener Profile Setup) Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_blank code.
class DundaVerifyOtpScreen extends StatefulWidget {
  const DundaVerifyOtpScreen({super.key});

  @override
  State<DundaVerifyOtpScreen> createState() => _DundaVerifyOtpScreenState();
}

class _DundaVerifyOtpScreenState extends State<DundaVerifyOtpScreen> {
  final TextEditingController _handleController =
      TextEditingController(text: 'global_grooves');
  final FocusNode _handleFocusNode = FocusNode();

  bool _isAutofilled = false; // Box 4 filled with '4' when #autofill-btn tapped
  bool _isHandleFocused = false;
  int _selectedDialectIndex =
      0; // 0: Cibemba, 1: Chinyanja, 2: English (ZED), 3: Chitonga

  int _secondsRemaining = 28;
  Timer? _resendTimer;

  bool _isAutofillHovered = false;
  bool _isAutofillPressed = false;
  bool _isVerifyHovered = false;
  bool _isVerifyPressed = false;

  static const List<String> _dialects = [
    'Cibemba',
    'Chinyanja',
    'English (Global)',
    'Chitonga',
  ];

  @override
  void initState() {
    super.initState();
    _handleFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isHandleFocused = _handleFocusNode.hasFocus);
      }
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _handleController.dispose();
    _handleFocusNode.dispose();
    super.dispose();
  }

  String get _formattedTimer {
    final secs = _secondsRemaining.toString().padLeft(2, '0');
    return '00:$secs';
  }

  void _handleAutofill() {
    if (_isAutofilled) return;
    setState(() {
      _isAutofilled = true;
    });
  }

  void _triggerChannelResend(String channelName) {
    _resendTimer?.cancel();
    setState(() {
      _secondsRemaining = 30;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'New 4-digit verification code dispatched via $channelName',
        ),
      ),
    );
  }

  void _openOtpSupportSheet() {
    final p = DundaPalette.of(context);
    const supportNumber = DundaStateController.supportPhoneDisplay;
    const supportEmail = DundaStateController.supportEmail;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DundaColors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'WhatsApp Dunda Verification Help',
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  'Reach us on WhatsApp or email $supportEmail.',
                  style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.copy_rounded,
                    color: DundaColors.primary,
                  ),
                  title: Text(
                    'Copy WhatsApp Support Contact',
                    style: DundaTypography.bodyMd(color: p.onSurface),
                  ),
                  subtitle: Text(
                    'Direct WhatsApp Concierge',
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      const ClipboardData(text: supportNumber),
                    );
                    if (!sheetCtx.mounted) return;
                    Navigator.of(sheetCtx).pop();
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Copied WhatsApp Support contact to clipboard'),
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.auto_fix_high_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: Text(
                    'Auto-Fill Verification Code (5824)',
                    style: DundaTypography.bodyMd(color: p.onSurface),
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _handleAutofill();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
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
          top: topPadding,
          bottom: bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Navigation Bar
            _buildTopNavBar(),

            // Main Content Stack (`px-gutter space-y-space-lg`)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 2. Visual Hero Icon & Status
                  _buildHeroStatusSection(),
                  const SizedBox(height: 16), // space-y-space-lg

                  // 3. OTP Input Section
                  _buildOtpInputSection(),
                  const SizedBox(height: 16), // space-y-space-lg

                  // 4. Instant Profile Setup (Listener Profile Setup)
                  _buildListenerProfileSetupSection(),
                  const SizedBox(height: 16), // space-y-space-lg

                  // 5. Primary Action & Security Footer
                  _buildPrimaryActionAndFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. Top Navigation Bar (`px-gutter py-space-md`)
  Widget _buildTopNavBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16, // px-gutter
        vertical: 12, // py-space-md
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          PressableScaleButton(
            pressedScale: 0.95,
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacementNamed('/signup');
              }
            },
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
                size: 18, // text-headline-md
                color: DundaColors.onSurface,
              ),
            ),
          ),

          // Center Brand
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24, // w-6
                height: 24, // h-6
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8), // rounded-lg
                  boxShadow: [
                    BoxShadow(
                      color:
                          DundaColors.primaryContainer.withValues(alpha: 0.20),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  size: 14,
                  color: DundaColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs
              Text(
                'DUNDA',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(letterSpacing: 0.05 * 18), // tracking-wider
              ),
            ],
          ),

          // Right Secured Pill
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8, // px-space-sm
              vertical: 4, // py-1
            ),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _OtpPulseDot(
                  size: 6, // w-1.5 h-1.5
                  color: DundaColors.primary,
                ),
                const SizedBox(width: 4), // gap-space-xs
                Text(
                  'SECURED',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    letterSpacing: 0.05 * 10, // tracking-wider
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Visual Hero Icon & Status
  Widget _buildHeroStatusSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 4), // pt-space-xs
      child: Column(
        children: [
          // Icon Circle with Neon Emerald Aura & Check Badge
          SizedBox(
            width: 80, // w-20
            height: 80, // h-20
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Ambient Neon Emerald Aura
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color:
                          DundaColors.primaryContainer.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Main Shield Icon Circle
                Container(
                  width: 64, // w-16
                  height: 64, // h-16
                  decoration: const BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: 32, // text-display-lg-mobile
                    color: DundaColors.primary,
                  ),
                ),
                // Bottom-Right Check Badge
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Container(
                    width: 24, // w-6
                    height: 24, // h-6
                    decoration: const BoxDecoration(
                      color: DundaColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 16, // w-4
                      height: 16, // h-4
                      decoration: const BoxDecoration(
                        color: DundaColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '✓',
                        style: DundaTypography.labelSm(
                          color: DundaColors.onPrimary,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12), // mb-space-md

          // Headline
          Text(
            'Verify your number',
            textAlign: TextAlign.center,
            style: DundaTypography.headlineXl(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4), // mt-1
          Text(
            'We sent a 4-digit security code to',
            textAlign: TextAlign.center,
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8), // mt-space-sm

          // Carrier & Phone Pill Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, // px-space-md
              vertical: 4, // py-space-xs
            ),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Container(
                  width: 8, // w-2
                  height: 8, // h-2
                  decoration: const BoxDecoration(
                    color: DundaColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  'AIRTEL ZM',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.05 * 10,
                  ),
                ),
                Text(
                  '•',
                  style: DundaTypography.labelMd(
                    color: DundaColors.outlineVariant,
                  ),
                ),
                Text(
                  '+260 97 458 9211',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 0.05 * 12),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).maybePop();
                  },
                  child: Text(
                    'EDIT',
                    style: DundaTypography.labelSm(
                      color: DundaColors.secondary,
                      letterSpacing: 0.05 * 10,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: DundaColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 3. OTP Input Section (`bg-surface-container-low rounded-xl p-space-lg shadow-sm`)
  Widget _buildOtpInputSection() {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-lg
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 4 PIN Boxes (`gap-space-md` = 12px)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOtpDigitBox('5'),
                const SizedBox(width: 12), // gap-space-md
                _buildOtpDigitBox('8'),
                const SizedBox(width: 12),
                _buildOtpDigitBox('2'),
                const SizedBox(width: 12),
                _isAutofilled
                    ? _buildOtpDigitBox('4')
                    : Container(
                        width: 56, // w-14
                        height: 64, // h-16
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12), // rounded-xl
                        ),
                        alignment: Alignment.center,
                        child: const _OtpPulseCursor(),
                      ),
              ],
            ),
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Auto-fill SMS Notification Pill (`#autofill-btn`)
          IgnorePointer(
            ignoring: _isAutofilled,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _isAutofilled ? 0.50 : 1.0,
              child: MouseRegion(
                onEnter: (_) => setState(() => _isAutofillHovered = true),
                onExit: (_) => setState(() => _isAutofillHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTapDown: (_) => setState(() => _isAutofillPressed = true),
                  onTapUp: (_) => setState(() => _isAutofillPressed = false),
                  onTapCancel: () => setState(() => _isAutofillPressed = false),
                  onTap: _handleAutofill,
                  child: AnimatedScale(
                    scale: _isAutofillPressed ? 0.99 : 1.0,
                    duration: const Duration(milliseconds: 150),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(8), // p-space-sm
                      decoration: BoxDecoration(
                        color: _isAutofillHovered
                            ? DundaColors.surfaceBright
                            : DundaColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8), // rounded-lg
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.sms_outlined,
                                  size: 18, // text-headline-md
                                  color: DundaColors.primary,
                                ),
                                const SizedBox(width: 8), // gap-space-sm
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Auto-detected SMS:',
                                        style: DundaTypography.labelMd(
                                          color: DundaColors.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      RichText(
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        text: TextSpan(
                                          style: DundaTypography.bodySm(
                                            color: DundaColors.onSurfaceVariant,
                                          ),
                                          children: [
                                            const TextSpan(text: 'Code is '),
                                            TextSpan(
                                              text: '5824',
                                              style: DundaTypography.bodySm(
                                                color: DundaColors.secondary,
                                              ).copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const TextSpan(
                                              text: ' for Dunda app',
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
                          const SizedBox(width: 8), // ml-2
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // px-space-sm
                              vertical: 4, // py-1
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.primary,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              'TAP TO FILL',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onPrimary,
                                fontWeight: FontWeight.w700,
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
          const SizedBox(height: 16), // space-y-space-md + pt-space-xs

          // Resend & Timers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14, // text-body-md
                    color: DundaColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4), // gap-1
                  Text(
                    'Resend code in',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                _formattedTimer,
                style: DundaTypography.labelMd(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.10 * 12), // tracking-widest
              ),
            ],
          ),
          const SizedBox(height: 12), // space-y-space-sm + pt-1

          // WhatsApp Alternative & Call Audio Code
          Row(
            children: [
              Expanded(
                child: _buildResendChannelButton(
                  icon: Icons.chat_rounded,
                  iconColor: DundaColors.primary,
                  label: 'Via WhatsApp',
                  onTap: () => _triggerChannelResend('WhatsApp'),
                ),
              ),
              const SizedBox(width: 8), // gap-space-sm
              Expanded(
                child: _buildResendChannelButton(
                  icon: Icons.phone_in_talk_rounded,
                  iconColor: DundaColors.secondary,
                  label: 'Call Audio Code',
                  onTap: () => _triggerChannelResend('Voice Call'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpDigitBox(String digit) {
    return Container(
      width: 56, // w-14
      height: 64, // h-16
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12), // rounded-xl
      ),
      alignment: Alignment.center,
      child: Text(
        digit,
        style: DundaTypography.displayLgMobile(
          color: DundaColors.secondary,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildResendChannelButton({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      pressedScale: 0.97,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8, // px-space-sm
          vertical: 8, // py-space-sm
        ),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18, // text-headline-md
              color: iconColor,
            ),
            const SizedBox(width: 4), // gap-space-xs
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurface,
                  letterSpacing: 0.025 * 10, // tracking-wide
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Instant Profile Setup (`Listener Profile Setup`)
  Widget _buildListenerProfileSetupSection() {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-lg
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32, // w-8
                      height: 32, // h-8
                      decoration: BoxDecoration(
                        color: DundaColors.secondaryContainer
                            .withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.radio_rounded,
                        size: 16, // text-body-lg
                        color: DundaColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 8), // gap-space-sm
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Listener Profile Setup',
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                            ),
                          ),
                          Text(
                            'Customize your radio feed',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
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
                  color: DundaColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'Optional',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Handle Input Field (`#handle-input`)
          Text(
            'LISTENER HANDLE',
            style: DundaTypography.labelSm(
              color: DundaColors.onSurfaceVariant,
              letterSpacing: 0.05 * 10, // tracking-wider
            ),
          ),
          const SizedBox(height: 4), // space-y-1
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: _isHandleFocused
                  ? DundaColors.surfaceBright
                  : DundaColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 12, // left-3
                  child: Text(
                    '@',
                    style: DundaTypography.headlineMd(
                      color: DundaColors.secondary,
                    ),
                  ),
                ),
                TextField(
                  controller: _handleController,
                  focusNode: _handleFocusNode,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ),
                  cursorColor: DundaColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(
                      left: 32, // pl-8
                      right: 40, // pr-10
                      top: 10, // py-space-sm
                      bottom: 10,
                    ),
                    border: InputBorder.none,
                    hintText: 'e.g. Beat_Vibes',
                    hintStyle: DundaTypography.bodyMd(
                      color: DundaColors.outline,
                    ),
                  ),
                ),
                const Positioned(
                  right: 12, // right-3
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16, // text-body-lg
                    color: DundaColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Favorite Language Selector (`#lang-chips`)
          Text(
            'PREFERRED BROADCAST DIALECT',
            style: DundaTypography.labelSm(
              color: DundaColors.onSurfaceVariant,
              letterSpacing: 0.05 * 10, // tracking-wider
            ),
          ),
          const SizedBox(height: 6), // space-y-1.5
          Wrap(
            spacing: 6, // gap-1.5
            runSpacing: 6,
            children: [
              for (int i = 0; i < _dialects.length; i++)
                _buildDialectChip(
                  label: _dialects[i],
                  isActive: _selectedDialectIndex == i,
                  onTap: () => setState(() => _selectedDialectIndex = i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDialectChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      pressedScale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: 12, // px-space-md
          vertical: 6, // py-1.5
        ),
        decoration: BoxDecoration(
          color: isActive
              ? DundaColors.primary.withValues(alpha: 0.10)
              : DundaColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          label,
          style: DundaTypography.labelSm(
            color:
                isActive ? DundaColors.primary : DundaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  /// 5. Primary Action & Security Footer
  Widget _buildPrimaryActionAndFooter() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 4, // pt-space-xs
        bottom: 16, // pb-space-lg
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Verify & Start Listening CTA
          MouseRegion(
            onEnter: (_) => setState(() => _isVerifyHovered = true),
            onExit: (_) => setState(() => _isVerifyHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isVerifyPressed = true),
              onTapUp: (_) => setState(() => _isVerifyPressed = false),
              onTapCancel: () => setState(() => _isVerifyPressed = false),
              onTap: () {
                final handle = _handleController.text.trim();
                final appState = DundaStateController.instance;
                appState.signIn(
                  identifier: handle.isNotEmpty
                      ? (handle.startsWith('@') ? handle : '@$handle')
                      : null,
                );
                Navigator.of(context).pushNamed('/onboarding-step1');
              },
              child: AnimatedScale(
                scale: _isVerifyPressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12, // py-space-md
                  ),
                  decoration: BoxDecoration(
                    color: _isVerifyHovered
                        ? DundaColors.primaryFixed
                        : DundaColors.primary,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: DundaColors.primary.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Verify & Start Listening',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18, // text-headline-md
                        color: DundaColors.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Trust Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 12, // text-body-sm
                color: DundaColors.outline,
              ),
              const SizedBox(width: 4), // gap-space-xs
              Flexible(
                child: Text(
                  'SAFE LOGIN • WE NEVER SAVE YOUR PIN',
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelSm(
                    color: DundaColors.outline,
                    letterSpacing: 0.025 * 10, // tracking-wide
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // space-y-space-md + pt-space-xs

          // Support Channel Link
          GestureDetector(
            onTap: _openOtpSupportSheet,
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
                children: [
                  const TextSpan(text: "Didn't receive code? "),
                  TextSpan(
                    text: 'WhatsApp Dunda Support',
                    style: DundaTypography.bodySm(
                      color: DundaColors.secondary,
                    ).copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: DundaColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpPulseDot extends StatefulWidget {
  final double size;
  final Color color;

  const _OtpPulseDot({
    required this.size,
    required this.color,
  });

  @override
  State<_OtpPulseDot> createState() => _OtpPulseDotState();
}

class _OtpPulseDotState extends State<_OtpPulseDot>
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
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _OtpPulseCursor extends StatefulWidget {
  const _OtpPulseCursor();

  @override
  State<_OtpPulseCursor> createState() => _OtpPulseCursorState();
}

class _OtpPulseCursorState extends State<_OtpPulseCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.25,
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
        width: 2, // w-0.5
        height: 32, // h-8
        decoration: BoxDecoration(
          color: DundaColors.primary,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: [
            BoxShadow(
              color: DundaColors.primary.withValues(alpha: 0.50),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}
