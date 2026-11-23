import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 13: Dunda — Welcome Back / Sign In Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaLoginScreen extends StatefulWidget {
  const DundaLoginScreen({super.key});

  @override
  State<DundaLoginScreen> createState() => _DundaLoginScreenState();
}

class _DundaLoginScreenState extends State<DundaLoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _identifierFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isIdentifierFocused = false;
  bool _isPasswordFocused = false;
  bool _obscurePassword = true; // Toggled by #toggle-pwd-btn

  bool _isBackHovered = false;
  bool _isTogglePwdHovered = false;
  bool _isForgotPwdHovered = false;
  bool _isSignInHovered = false;
  bool _isSignInPressed = false;
  bool _isWhatsAppHovered = false;
  bool _isWhatsAppPressed = false;
  bool _isGoogleHovered = false;
  bool _isGooglePressed = false;
  bool _isCreateAccountHovered = false;
  String? _errorMessage;
  String _lastIdentifierText = '';
  String _lastPasswordText = '';

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(_clearError);
    _passwordController.addListener(_clearError);
    _identifierFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isIdentifierFocused = _identifierFocusNode.hasFocus);
      }
    });
    _passwordFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isPasswordFocused = _passwordFocusNode.hasFocus);
      }
    });
  }

  void _clearError() {
    final nextId = _identifierController.text;
    final nextPwd = _passwordController.text;
    final textChanged =
        nextId != _lastIdentifierText || nextPwd != _lastPasswordText;
    _lastIdentifierText = nextId;
    _lastPasswordText = nextPwd;
    if (textChanged && _errorMessage != null && mounted) {
      setState(() => _errorMessage = null);
    }
  }

  @override
  void dispose() {
    _identifierController.removeListener(_clearError);
    _passwordController.removeListener(_clearError);
    _identifierController.dispose();
    _passwordController.dispose();
    _identifierFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  Future<void> _handleSignIn({String? provider}) async {
    final identifier = _identifierController.text.trim();
    if (provider == null) {
      if (identifier.isEmpty) {
        setState(() {
          _errorMessage = 'Enter your mobile number or email address';
        });
        _identifierFocusNode.requestFocus();
        return;
      }
      if (_passwordController.text.length < 6) {
        setState(() {
          _errorMessage = 'Password must be at least 6 characters';
        });
        _passwordFocusNode.requestFocus();
        return;
      }
      final authError =
          await DundaStateController.instance.authenticateWithFirebase(
        identifier: identifier,
        password: _passwordController.text,
      );
      if (!mounted) return;
      if (authError != null) {
        setState(() {
          _errorMessage = authError;
        });
        return;
      }
    } else {
      DundaStateController.instance.signIn(
        identifier: identifier,
        providerLabel: provider,
      );
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          // Main Scrollable Form Content (`flex flex-col relative w-full flex-grow bg-surface px-margin pt-16 pb-safe`)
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
                  // 1. Brand Ambient Soundwave Glow & Header
                  _buildBrandSoundwaveHeader(),

                  // 2. Spacious Login Form (#dunda-login-form)
                  _buildLoginForm(),

                  // 3. Clean Airy Divider ("or continue with")
                  _buildAiryDivider(),

                  // 4. Social Auth Options (WhatsApp & Google)
                  _buildSocialAuthGrid(),

                  // 5. Bottom Navigation & Safety Signal
                  _buildBottomSafetySignal(),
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

  /// 1. Brand Ambient Soundwave Glow & Clean Typography Header
  Widget _buildBrandSoundwaveHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 32, // pt-8
        bottom: 24, // pb-6
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Ambient Glow (`absolute -top-6 w-44 h-44 bg-primary-container/10 rounded-full blur-3xl`)
          Positioned(
            top: -56,
            child: IgnorePointer(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                child: Container(
                  width: 176, // w-44
                  height: 176, // h-44
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),

          Column(
            children: [
              // Minimalist Dynamic Soundwave Icon (`w-14 h-14 rounded-full bg-surface-container-high shadow-lg mb-6`)
              Container(
                width: 56, // w-14
                height: 56, // h-14
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  height: 24, // h-6
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const _LoginPulseBar(height: 12), // h-3 animate-pulse
                      const SizedBox(width: 3), // gap-[3px]
                      _buildStaticSoundwaveBar(20), // h-5
                      const SizedBox(width: 3),
                      const _LoginPulseBar(height: 24), // h-6 animate-pulse
                      const SizedBox(width: 3),
                      _buildStaticSoundwaveBar(16), // h-4
                      const SizedBox(width: 3),
                      _buildStaticSoundwaveBar(8), // h-2
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24), // mb-6

              // Clean Typography Header (`Welcome Back`)
              Text(
                'Welcome Back',
                textAlign: TextAlign.center,
                style: DundaTypography.headlineXl(
                  color: DundaColors.onSurface,
                ),
              ),
              const SizedBox(height: 8), // mt-2
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320), // max-w-xs
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8), // px-2
                  child: Text(
                    'Sign in to listen to your music, live radio, and saved songs.',
                    textAlign: TextAlign.center,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStaticSoundwaveBar(double height) {
    return Container(
      width: 4, // w-1
      height: height,
      decoration: BoxDecoration(
        color: DundaColors.primaryContainer,
        borderRadius: BorderRadius.circular(9999),
      ),
    );
  }

  /// 2. Spacious Login Form (`#dunda-login-form`)
  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.only(top: 8), // mt-2
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Identifier Field (`Mobile Number or Email`)
          Text(
            'Mobile Number or Email',
            style: DundaTypography.labelMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8), // gap-y-2
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 56, // h-14
            decoration: BoxDecoration(
              color: _isIdentifierFocused
                  ? DundaColors.surfaceContainerHighest
                  : DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12), // rounded-xl
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                TextField(
                  controller: _identifierController,
                  focusNode: _identifierFocusNode,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ),
                  cursorColor: DundaColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(
                      left: 16, // px-4
                      right: 44,
                      top: 18,
                      bottom: 18,
                    ),
                    border: InputBorder.none,
                    hintText: '+260 97X XXX XXX or name@email.com',
                    hintStyle: DundaTypography.bodyMd(
                      color: DundaColors.outline.withValues(alpha: 0.70),
                    ),
                  ),
                ),
                const Positioned(
                  right: 16, // right-4
                  child: IgnorePointer(
                    child: Icon(
                      Icons.call_outlined,
                      size: 20,
                      color: DundaColors.outline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20), // gap-y-5

          // Password Field (`Password`)
          Text(
            'Password',
            style: DundaTypography.labelMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8), // gap-y-2
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 56, // h-14
            decoration: BoxDecoration(
              color: _isPasswordFocused
                  ? DundaColors.surfaceContainerHighest
                  : DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12), // rounded-xl
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                TextField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  obscureText: _obscurePassword,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ),
                  cursorColor: DundaColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(
                      left: 16, // pl-4
                      right: 48, // pr-12
                      top: 18,
                      bottom: 18,
                    ),
                    border: InputBorder.none,
                    hintText: '••••••••••••',
                    hintStyle: DundaTypography.bodyMd(
                      color: DundaColors.outline.withValues(alpha: 0.70),
                    ),
                  ),
                ),
                Positioned(
                  right: 12, // right-3
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _isTogglePwdHovered = true),
                    onExit: (_) => setState(() => _isTogglePwdHovered = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _togglePasswordVisibility,
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        width: 40, // w-10
                        height: 40, // h-10
                        child: Center(
                          child: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: _isTogglePwdHovered
                                ? DundaColors.onSurface
                                : DundaColors.outline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12), // gap-y-2 + pt-1

          // Forgot Password Link (`flex justify-end pt-1`)
          Align(
            alignment: Alignment.centerRight,
            child: MouseRegion(
              onEnter: (_) => setState(() => _isForgotPwdHovered = true),
              onExit: (_) => setState(() => _isForgotPwdHovered = false),
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pushNamed('/forgot-password');
                },
                child: Text(
                  'Forgot Password?',
                  style: DundaTypography.labelMd(
                    color: _isForgotPwdHovered
                        ? DundaColors.primaryFixed
                        : DundaColors.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: DundaColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _errorMessage!,
                style: DundaTypography.bodySm(color: DundaColors.error),
              ),
            ),
            const SizedBox(height: 14),
          ] else
            const SizedBox(height: 20),

          // Primary Electric Emerald Action Button (`Sign In`)
          MouseRegion(
            onEnter: (_) => setState(() => _isSignInHovered = true),
            onExit: (_) => setState(() => _isSignInHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isSignInPressed = true),
              onTapUp: (_) => setState(() => _isSignInPressed = false),
              onTapCancel: () => setState(() => _isSignInPressed = false),
              onTap: _handleSignIn,
              child: AnimatedScale(
                scale: _isSignInPressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 56, // h-14
                  decoration: BoxDecoration(
                    color: _isSignInHovered
                        ? DundaColors.primary
                        : DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sign In',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 8), // gap-2
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: DundaColors.onPrimaryContainer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Clean Airy Divider (`or continue with`)
  Widget _buildAiryDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32), // my-8
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 1, // h-[1px]
            color: DundaColors.surfaceContainerHighest,
          ),
          Container(
            color: DundaColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16), // px-4
            child: Text(
              'OR CONTINUE WITH',
              style: DundaTypography.labelSm(
                color: DundaColors.outline,
                letterSpacing: 0.10 * 10, // tracking-widest
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Social Auth Options (`WhatsApp` & `Google`)
  Widget _buildSocialAuthGrid() {
    return Row(
      children: [
        // WhatsApp 1-Tap Option
        Expanded(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isWhatsAppHovered = true),
            onExit: (_) => setState(() => _isWhatsAppHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isWhatsAppPressed = true),
              onTapUp: (_) => setState(() => _isWhatsAppPressed = false),
              onTapCancel: () => setState(() => _isWhatsAppPressed = false),
              onTap: () => _handleSignIn(provider: 'WhatsApp'),
              child: AnimatedScale(
                scale: _isWhatsAppPressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 56, // h-14
                  padding: const EdgeInsets.symmetric(horizontal: 16), // px-4
                  decoration: BoxDecoration(
                    color: _isWhatsAppHovered
                        ? DundaColors.surfaceContainerHigh
                        : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12), // rounded-xl
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.chat_outlined,
                        size: 22,
                        color: DundaColors.primary,
                      ),
                      const SizedBox(width: 10), // gap-2.5
                      Flexible(
                        child: Text(
                          'WhatsApp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelMd(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w600,
                          ).copyWith(letterSpacing: 0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12), // gap-3

        // Google Option
        Expanded(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isGoogleHovered = true),
            onExit: (_) => setState(() => _isGoogleHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isGooglePressed = true),
              onTapUp: (_) => setState(() => _isGooglePressed = false),
              onTapCancel: () => setState(() => _isGooglePressed = false),
              onTap: () => _handleSignIn(provider: 'Google'),
              child: AnimatedScale(
                scale: _isGooglePressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 56, // h-14
                  padding: const EdgeInsets.symmetric(horizontal: 16), // px-4
                  decoration: BoxDecoration(
                    color: _isGoogleHovered
                        ? DundaColors.surfaceContainerHigh
                        : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12), // rounded-xl
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20, // w-5
                        height: 20, // h-5
                        child: CustomPaint(
                          painter: _LoginGoogleLogoPainter(),
                        ),
                      ),
                      const SizedBox(width: 10), // gap-2.5
                      Text(
                        'Google',
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ).copyWith(letterSpacing: 0),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 5. Bottom Navigation & Safety Signal
  Widget _buildBottomSafetySignal() {
    return Padding(
      padding: const EdgeInsets.only(top: 40), // pt-10
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              Text(
                "Don't have an account?",
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              MouseRegion(
                onEnter: (_) => setState(() => _isCreateAccountHovered = true),
                onExit: (_) => setState(() => _isCreateAccountHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/signup');
                  },
                  child: Text(
                    'Create Account',
                    style: DundaTypography.labelMd(
                      color: _isCreateAccountHovered
                          ? DundaColors.primaryFixed
                          : DundaColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // gap-y-4
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 15,
                color: DundaColors.outline.withValues(alpha: 0.80),
              ),
              const SizedBox(width: 6), // gap-1.5
              Flexible(
                child: Text(
                  'Your number and password are always safe',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelSm(
                    color: DundaColors.outline.withValues(alpha: 0.80),
                    letterSpacing: 0.025 * 10, // tracking-wide
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoginPulseBar extends StatefulWidget {
  final double height;

  const _LoginPulseBar({required this.height});

  @override
  State<_LoginPulseBar> createState() => _LoginPulseBarState();
}

class _LoginPulseBarState extends State<_LoginPulseBar>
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
        width: 4, // w-1
        height: widget.height,
        decoration: BoxDecoration(
          color: DundaColors.primaryContainer,
          borderRadius: BorderRadius.circular(9999),
        ),
      ),
    );
  }
}

/// Exact 4-color Google "G" SVG path painter (`viewBox="0 0 24 24"`).
class _LoginGoogleLogoPainter extends CustomPainter {
  const _LoginGoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Blue (#4285F4)
    final bluePath = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.36, 18.42, 22.56, 15.60, 22.56, 12.25)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = const Color(0xFF4285F4));

    // Green (#34A853)
    final greenPath = Path()
      ..moveTo(12.0, 23.0)
      ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12.0, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.70, 5.84, 14.10)
      ..lineTo(2.18, 14.10)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.70, 23.0, 12.0, 23.0)
      ..close();
    canvas.drawPath(greenPath, Paint()..color = const Color(0xFF34A853));

    // Yellow (#FBBC05)
    final yellowPath = Path()
      ..moveTo(5.84, 14.09)
      ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12.0)
      ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
      ..lineTo(5.84, 7.06)
      ..lineTo(2.18, 7.06)
      ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
      ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.94)
      ..lineTo(5.03, 14.72)
      ..lineTo(5.84, 14.09)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = const Color(0xFFFBBC05));

    // Red (#EA4335)
    final redPath = Path()
      ..moveTo(12.0, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1.0, 12.0, 1.0)
      ..cubicTo(7.70, 1.0, 3.99, 3.47, 2.18, 7.06)
      ..lineTo(5.84, 9.90)
      ..cubicTo(6.71, 7.30, 9.14, 5.38, 12.0, 5.38)
      ..close();
    canvas.drawPath(redPath, Paint()..color = const Color(0xFFEA4335));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

