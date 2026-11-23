import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/firebase_auth_service.dart';
import '../services/radio_http_client.dart';
import '../state/dunda_state_controller.dart';

enum _DeliveryMode { sms, email }

enum _SendCodeState { idle, sending, sent }

/// Screen 12: Dunda — Forgot Password / Account Recovery Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaForgotPasswordScreen extends StatefulWidget {
  const DundaForgotPasswordScreen({super.key});

  @override
  State<DundaForgotPasswordScreen> createState() =>
      _DundaForgotPasswordScreenState();
}

class _DundaForgotPasswordScreenState extends State<DundaForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  _DeliveryMode _deliveryMode = _DeliveryMode.sms;
  _SendCodeState _sendCodeState = _SendCodeState.idle;

  final TextEditingController _identifierController = TextEditingController();
  final FocusNode _identifierFocusNode = FocusNode();

  Timer? _sendTimer;
  late final AnimationController _spinController;

  bool _isBackHovered = false;
  bool _isSubmitHovered = false;
  bool _isSubmitPressed = false;
  bool _isSignInHovered = false;
  bool _isSupportHovered = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _spinController.dispose();
    _identifierController.dispose();
    _identifierFocusNode.dispose();
    super.dispose();
  }

  void _selectDeliveryMode(_DeliveryMode mode) {
    setState(() {
      _deliveryMode = mode;
    });
    _identifierFocusNode.requestFocus();
  }

  void _handleSendCode() {
    if (_sendCodeState != _SendCodeState.idle) return;

    setState(() {
      _sendCodeState = _SendCodeState.sending;
    });
    _spinController.repeat();

    final identifier = _identifierController.text.trim();
    if (_deliveryMode == _DeliveryMode.email &&
        !isFlutterTestEnv &&
        identifier.contains('@')) {
      unawaited(
        FirebaseAuthService.instance
            .sendPasswordResetEmail(identifier)
            .catchError((_) {}),
      );
    }

    _sendTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _spinController.stop();
      setState(() {
        _sendCodeState = _SendCodeState.sent;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    final p = DundaPalette.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          // Main Content (`flex flex-col relative w-full flex-grow bg-surface px-margin pt-16 pb-safe`)
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                left: 16, // px-margin
                right: 16,
                top: topPadding + 64, // pt-16
                bottom: bottomPadding + 64, // pb-safe + pb-16
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Recovery Visual & Status Glow
                  _buildRecoveryVisualSection(),

                  // 2. Delivery Method Switcher
                  _buildDeliveryMethodSwitcher(),

                  // 3. Form Field
                  _buildIdentifierFormField(),

                  // 4. Primary Action (#submit-btn)
                  _buildPrimaryActionButton(),

                  // 5. Reassuring Feedback Toast (#toast-sent)
                  if (_sendCodeState == _SendCodeState.sent)
                    _buildDispatchedToast(),

                  const SizedBox(height: 24),

                  // 6. Supportive Navigation & Help (mt-auto)
                  _buildSupportiveFooter(),
                ],
              ),
            ),
          ),

          // Fixed Top Header (`fixed top-0 inset-x-0 z-50 bg-surface/80 backdrop-blur-xl shadow-[0_1px_8px_rgba(0,0,0,0.04)] pt-safe`)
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

  /// Fixed Top Header (`<header class="fixed top-0 inset-x-0 z-50 bg-surface/80 backdrop-blur-xl shadow-[0_1px_8px_rgba(0,0,0,0.04)] pt-safe">`)
  Widget _buildFixedHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surface.withValues(alpha: 0.80),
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
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-margin
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button (`w-11 h-11 -ml-2 rounded-full`)
                  Transform.translate(
                    offset: const Offset(-8, 0), // -ml-2
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _isBackHovered = true),
                      onExit: (_) => setState(() => _isBackHovered = false),
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context)
                                .pushReplacementNamed('/home');
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          width: 44, // w-11
                          height: 44, // h-11
                          child: Center(
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 24,
                              color: _isBackHovered
                                  ? DundaColors.primary
                                  : DundaColors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Center Brand (`DUNDA` + glowing dot)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8, // w-2
                        height: 8, // h-2
                        decoration: BoxDecoration(
                          color: DundaColors.primaryContainer,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E676)
                                  .withValues(alpha: 0.50),
                              blurRadius: 8,
                            ),
                          ],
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

                  const SizedBox(width: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 1. Recovery Visual & Status Glow
  Widget _buildRecoveryVisualSection() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 16, // mt-4
        bottom: 32, // mb-8
      ),
      child: Column(
        children: [
          // Icon Circle with Glow (`relative flex items-center justify-center mb-6`)
          SizedBox(
            width: 80, // w-20
            height: 80, // h-20
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer blurred glow (`w-20 h-20 rounded-full bg-primary/10 blur-xl`)
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: DundaColors.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Inner circle (`w-16 h-16 rounded-full bg-surface-container-high shadow-lg shadow-black/40`)
                Container(
                  width: 64, // w-16
                  height: 64, // h-16
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.40),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    size: 30,
                    color: DundaColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24), // mb-6

          // Headline (`Forgot Password?`)
          Text(
            'Forgot Password?',
            textAlign: TextAlign.center,
            style: DundaTypography.headlineLg(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 12), // mb-3

          // Description (`max-w-xs mx-auto leading-relaxed`)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320), // max-w-xs
            child: Text(
              "No worries! Enter the mobile phone number or email address linked to your Dunda account and we'll send you a verification code.",
              textAlign: TextAlign.center,
              style: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(height: 1.625), // leading-relaxed
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Delivery Method Switcher (`#tab-sms` / `#tab-email`)
  Widget _buildDeliveryMethodSwitcher() {
    final isSms = _deliveryMode == _DeliveryMode.sms;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24), // mb-6
      child: Container(
        padding: const EdgeInsets.all(4), // p-1
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Row(
          children: [
            // Tab 1: Via SMS / WhatsApp (Instant)
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDeliveryMode(_DeliveryMode.sms),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-3
                    vertical: 10, // py-2.5
                  ),
                  decoration: BoxDecoration(
                    color: isSms
                        ? DundaColors.surfaceContainerHigh
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: isSms
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_outlined,
                        size: 16,
                        color: isSms
                            ? DundaColors.primary
                            : DundaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6), // gap-1.5
                      Flexible(
                        child: Text(
                          'Via SMS / WhatsApp (Instant)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelMd(
                            color: isSms
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4), // gap-1

            // Tab 2: Via Email
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDeliveryMode(_DeliveryMode.email),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-3
                    vertical: 10, // py-2.5
                  ),
                  decoration: BoxDecoration(
                    color: !isSms
                        ? DundaColors.surfaceContainerHigh
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: !isSms
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.mail_outline_rounded,
                        size: 16,
                        color: !isSms
                            ? DundaColors.primary
                            : DundaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6), // gap-1.5
                      Flexible(
                        child: Text(
                          'Via Email',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelMd(
                            color: !isSms
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Form Field (`Mobile Number or Email`)
  Widget _buildIdentifierFormField() {
    final isSms = _deliveryMode == _DeliveryMode.sms;

    return Padding(
      padding: const EdgeInsets.only(bottom: 32), // mb-8
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 4, // ml-1
              bottom: 8, // mb-2
            ),
            child: Text(
              'Mobile Number or Email',
              style: DundaTypography.labelMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ),

          // Input Container (`bg-surface-container-high rounded-xl overflow-hidden shadow-md shadow-black/20`)
          Container(
            height: 48, // h-12
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12), // rounded-xl
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                // Country / Identifier Pill (`#prefix-pill`, shown in SMS mode)
                if (isSms)
                  Container(
                    height: 48,
                    padding: const EdgeInsets.only(
                      left: 14, // pl-3.5
                      right: 8, // pr-2
                    ),
                    color: DundaColors.surfaceContainerHighest,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ZM',
                          style: DundaTypography.labelMd(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4), // gap-1
                        Text(
                          '+260',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),

                // Text Field (`#identifier-input`)
                Expanded(
                  child: TextField(
                    controller: _identifierController,
                    focusNode: _identifierFocusNode,
                    keyboardType: isSms
                        ? TextInputType.phone
                        : TextInputType.emailAddress,
                    style: DundaTypography.bodyLg(
                      color: DundaColors.onSurface,
                    ),
                    cursorColor: DundaColors.primary,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, // px-3
                        vertical: 12,
                      ),
                      border: InputBorder.none,
                      hintText: isSms ? '97X XXX XXX' : 'your@email.com',
                      hintStyle: DundaTypography.bodyLg(
                        color: DundaColors.outline.withValues(alpha: 0.70),
                      ),
                    ),
                  ),
                ),

                // Right Icon (`#input-type-icon`)
                Padding(
                  padding: const EdgeInsets.only(right: 14), // pr-3.5
                  child: Icon(
                    isSms
                        ? Icons.smartphone_rounded
                        : Icons.alternate_email_rounded,
                    size: 20,
                    color: DundaColors.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // mt-2

          // Carrier Helper Text
          Padding(
            padding: const EdgeInsets.only(left: 4), // ml-1
            child: Row(
              children: [
                Container(
                  width: 6, // w-1.5
                  height: 6, // h-1.5
                  decoration: const BoxDecoration(
                    color: DundaColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6), // gap-1.5
                Expanded(
                  child: Text(
                    'Codes arrive within 10-15 seconds over Airtel, MTN & Zamtel',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant.withValues(alpha: 0.80),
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

  /// 4. Primary Action (`#submit-btn` — `Send Reset Code` / `Sending Code...` / `Code Sent`)
  Widget _buildPrimaryActionButton() {
    final isIdle = _sendCodeState == _SendCodeState.idle;
    final isSending = _sendCodeState == _SendCodeState.sending;
    final isSent = _sendCodeState == _SendCodeState.sent;

    final Color bgColor;
    if (isSent) {
      bgColor = DundaColors.surfaceContainerHighest;
    } else if (_isSubmitHovered && isIdle) {
      bgColor = DundaColors.primary;
    } else {
      bgColor = DundaColors.primaryContainer;
    }

    final Color fgColor =
        isSent ? DundaColors.onSurface : DundaColors.onPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 40), // mb-10
      child: MouseRegion(
        onEnter: (_) => setState(() => _isSubmitHovered = true),
        onExit: (_) => setState(() => _isSubmitHovered = false),
        cursor: isIdle ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTapDown: isIdle
              ? (_) => setState(() => _isSubmitPressed = true)
              : null,
          onTapUp: isIdle
              ? (_) => setState(() => _isSubmitPressed = false)
              : null,
          onTapCancel: isIdle
              ? () => setState(() => _isSubmitPressed = false)
              : null,
          onTap: isIdle ? _handleSendCode : null,
          child: AnimatedScale(
            scale: _isSubmitPressed ? 0.99 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: 24, // px-6
                vertical: 16, // py-4
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.primaryContainer.withValues(alpha: 0.20),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSending) ...[
                    RotationTransition(
                      turns: _spinController,
                      child: Icon(
                        Icons.autorenew_rounded,
                        size: 20,
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(width: 8), // gap-2
                    Flexible(
                      child: Text(
                        'Sending Code...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(color: fgColor),
                      ),
                    ),
                  ] else if (isSent) ...[
                    Flexible(
                      child: Text(
                        'Code Sent',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(color: fgColor),
                      ),
                    ),
                    const SizedBox(width: 8), // gap-2
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: fgColor,
                    ),
                  ] else ...[
                    Flexible(
                      child: Text(
                        'Send Reset Code',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(color: fgColor),
                      ),
                    ),
                    const SizedBox(width: 8), // gap-2
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: fgColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 5. Reassuring Feedback Toast (`#toast-sent`)
  Widget _buildDispatchedToast() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24), // mb-6
      child: Container(
        padding: const EdgeInsets.all(16), // p-4
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32, // w-8
              height: 32, // h-8
              decoration: BoxDecoration(
                color: DundaColors.primary.withValues(alpha: 0.20),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.mark_email_read_outlined,
                size: 18,
                color: DundaColors.primary,
              ),
            ),
            const SizedBox(width: 12), // gap-3
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Code Sent!',
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                    ),
                  ),
                  Text(
                    'Check your WhatsApp or SMS inbox for the 6-digit PIN.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
    );
  }

  /// 6. Supportive Navigation & Help (`mt-auto`)
  Widget _buildSupportiveFooter() {
    return Column(
      children: [
        // Remember your password? Sign In
        MouseRegion(
          onEnter: (_) => setState(() => _isSignInHovered = true),
          onExit: (_) => setState(() => _isSignInHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8), // py-2
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  Text(
                    'Remember your password?',
                    style: DundaTypography.bodyMd(
                      color: _isSignInHovered
                          ? DundaColors.primary
                          : DundaColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Sign In',
                    style: DundaTypography.titleSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16), // gap-4

        // Divider (`w-12 h-px bg-surface-container-highest my-1`)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4), // my-1
          child: Container(
            width: 48, // w-12
            height: 1, // h-px
            color: DundaColors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 16), // gap-4

        // Need help? Contact WhatsApp Support
        MouseRegion(
          onEnter: (_) => setState(() => _isSupportHovered = true),
          onExit: (_) => setState(() => _isSupportHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _openRecoverySupportSheet,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: 16, // px-4
                vertical: 8, // py-2
              ),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 8), // gap-2
                  Flexible(
                    child: Text(
                      'Need help? Contact WhatsApp Support',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: _isSupportHovered
                            ? DundaColors.onSurface
                            : DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openRecoverySupportSheet() {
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
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: DundaColors.primary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: DundaColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dunda Account Recovery Support',
                            style: DundaTypography.titleSm(color: p.onSurface),
                          ),
                          Text(
                            '$supportEmail • 24/7 WhatsApp Support',
                            style: DundaTypography.bodySm(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                        content: Text(
                          'WhatsApp Support contact copied to clipboard',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.sms_rounded,
                    color: DundaColors.secondary,
                  ),
                  title: Text(
                    'Resend via Backup SMS Gateway',
                    style: DundaTypography.bodyMd(color: p.onSurface),
                  ),
                  subtitle: Text(
                    'Triggers secondary Airtel / MTN / Zamtel relay',
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _handleSendCode();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
