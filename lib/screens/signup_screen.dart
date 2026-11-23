import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

class _DetectedCarrierInfo {
  final String name;
  final Color color;

  const _DetectedCarrierInfo({
    required this.name,
    required this.color,
  });
}

/// Screen 14: Dunda — Create Account / Registration Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaSignupScreen extends StatefulWidget {
  const DundaSignupScreen({super.key});

  @override
  State<DundaSignupScreen> createState() => _DundaSignupScreenState();
}

class _DundaSignupScreenState extends State<DundaSignupScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _fullNameFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isFullNameFocused = false;
  bool _isMobileFocused = false;
  bool _isPasswordFocused = false;

  bool _obscurePassword = true; // Toggled by #togglePassword
  bool _termsAccepted = true; // #termsCheck starts checked=""
  bool _isPasswordValidLength = false; // >= 8 characters
  _DetectedCarrierInfo? _detectedCarrier;

  bool _isBackHovered = false;
  bool _isTogglePwdHovered = false;
  bool _isTogglePwdPressed = false;
  bool _isCreateBtnHovered = false;
  bool _isCreateBtnPressed = false;
  bool _isSignInHovered = false;
  String? _errorMessage;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _fullNameFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isFullNameFocused = _fullNameFocusNode.hasFocus);
      }
    });
    _mobileFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isMobileFocused = _mobileFocusNode.hasFocus);
      }
    });
    _passwordFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isPasswordFocused = _passwordFocusNode.hasFocus);
      }
    });

    _mobileController.addListener(_onMobileInputChanged);
    _passwordController.addListener(_onPasswordInputChanged);

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.of(context).pushNamed('/terms-of-service');
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.of(context).pushNamed('/privacy-policy');
      };
  }

  @override
  void dispose() {
    _mobileController.removeListener(_onMobileInputChanged);
    _passwordController.removeListener(_onPasswordInputChanged);
    _fullNameController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _fullNameFocusNode.dispose();
    _mobileFocusNode.dispose();
    _passwordFocusNode.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  /// Carrier Auto-Detection based on Zambian mobile prefixes (`97`/`77`, `96`/`76`, `95`/`75`)
  void _onMobileInputChanged() {
    final val = _mobileController.text.replaceAll(RegExp(r'\D'), '');
    if (val != _mobileController.text) {
      _mobileController.value = TextEditingValue(
        text: val,
        selection: TextSelection.collapsed(offset: val.length),
      );
    }

    _DetectedCarrierInfo? detected;
    if (val.length >= 2) {
      final prefix = val.substring(0, 2);
      if (prefix == '97' || prefix == '77') {
        detected = const _DetectedCarrierInfo(
          name: 'Airtel',
          color: Color(0xFFFFB4AB),
        );
      } else if (prefix == '96' || prefix == '76') {
        detected = const _DetectedCarrierInfo(
          name: 'MTN MoMo',
          color: Color(0xFFFFDBCB),
        );
      } else if (prefix == '95' || prefix == '75') {
        detected = const _DetectedCarrierInfo(
          name: 'Zamtel Kwacha',
          color: Color(0xFF62FF96),
        );
      }
    }

    if (mounted) {
      setState(() {
        _detectedCarrier = detected;
      });
    }
  }

  void _onPasswordInputChanged() {
    final isValid = _passwordController.text.length >= 8;
    if (isValid != _isPasswordValidLength && mounted) {
      setState(() {
        _isPasswordValidLength = isValid;
      });
    }
  }

  Future<void> _handleCreateAccount() async {
    final fullName = _fullNameController.text.trim();
    final mobile = _mobileController.text.trim();
    if (fullName.isEmpty) {
      setState(() => _errorMessage = 'Please enter your full name');
      _fullNameFocusNode.requestFocus();
      return;
    }
    if (mobile.length < 7) {
      setState(() => _errorMessage = 'Enter a valid mobile number');
      _mobileFocusNode.requestFocus();
      return;
    }
    if (!_isPasswordValidLength) {
      setState(
        () => _errorMessage = 'Password must be at least 8 characters long',
      );
      _passwordFocusNode.requestFocus();
      return;
    }
    if (!_termsAccepted) {
      setState(
        () => _errorMessage =
            'Please accept Terms of Service & Privacy Policy to continue',
      );
      return;
    }
    setState(() => _errorMessage = null);
    final regError = await DundaStateController.instance.registerWithFirebase(
      fullName: fullName,
      mobileOrEmail: mobile,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (regError != null) {
      setState(() => _errorMessage = regError);
      return;
    }
    Navigator.of(context).pushNamed('/verify-otp');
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
                bottom: bottomPadding + 48, // pb-safe + pb-12
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Branding Accent & Atmosphere
                  _buildTopBrandingHeader(),

                  // 2. Registration Form (#signupForm)
                  _buildRegistrationForm(),

                  // 3. Clean Bottom Navigation Link ("Already have an account? Sign In")
                  _buildBottomSignInLink(),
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
                                .pushReplacementNamed('/login');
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

  /// 1. Top Branding Accent & Atmosphere
  Widget _buildTopBrandingHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 8, // mt-2
        bottom: 32, // mb-8
      ),
      child: Column(
        children: [
          // Pill Badge (`Zed Stream & Live FM`)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, // px-3
              vertical: 6, // py-1.5
            ),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _SignupPulseDot(),
                const SizedBox(width: 4), // gap-space-xs
                Text(
                  'GLOBAL STREAM & LIVE FM',
                  style: DundaTypography.labelSm(
                    color: DundaColors.secondary,
                    letterSpacing: 0.05 * 10, // tracking-wider
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16), // mb-4

          // Headline (`Create Account`)
          Text(
            'Create Account',
            textAlign: TextAlign.center,
            style: DundaTypography.headlineXl(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 8), // mb-2

          // Subtitle (`max-w-[280px]`)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              'Join thousands of listeners streaming global beats and live FM with zero data stress.',
              textAlign: TextAlign.center,
              style: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Registration Form (`#signupForm`)
  Widget _buildRegistrationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Field 1: Full Name
        Text(
          'Full Name',
          style: DundaTypography.labelMd(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6), // gap-1.5
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48, // h-12
          decoration: BoxDecoration(
            color: _isFullNameFocused
                ? DundaColors.surfaceContainerHigh
                : DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              const Positioned(
                left: 14, // left-3.5
                child: IgnorePointer(
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 20,
                    color: DundaColors.outline,
                  ),
                ),
              ),
              TextField(
                controller: _fullNameController,
                focusNode: _fullNameFocusNode,
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurface,
                ),
                cursorColor: DundaColors.primary,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.only(
                    left: 44, // pl-11
                    right: 16, // pr-4
                    top: 14,
                    bottom: 14,
                  ),
                  border: InputBorder.none,
                  hintText: 'e.g. Chileshe Mwewa',
                  hintStyle: DundaTypography.bodyMd(
                    color: DundaColors.outline,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20), // gap-5

        // Field 2: Zambian Mobile Number
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mobile Number',
              style: DundaTypography.labelMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            // Carrier Auto-Detect Badge (#carrierBadge)
            if (_detectedCarrier != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, // px-2
                  vertical: 2, // py-0.5
                ),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6, // w-1.5
                      height: 6, // h-1.5
                      decoration: BoxDecoration(
                        color: _detectedCarrier!.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4), // gap-1
                    Text(
                      _detectedCarrier!.name,
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6), // gap-1.5
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48, // h-12
          decoration: BoxDecoration(
            color: _isMobileFocused
                ? DundaColors.surfaceContainerHigh
                : DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Zambian Flag & Code Pill (`absolute left-2 flex items-center gap-1.5 px-2 py-1.5 bg-surface-container-high rounded-lg`)
              Positioned(
                left: 8, // left-2
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, // px-2
                    vertical: 6, // py-1.5
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2), // rounded-sm
                        child: const SizedBox(
                          width: 16, // w-4
                          height: 12, // h-3
                          child: CustomPaint(
                            painter: _ZambianFlagMicroPainter(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6), // gap-1.5
                      Text(
                        '+260',
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TextField(
                controller: _mobileController,
                focusNode: _mobileFocusNode,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                ],
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurface,
                ).copyWith(letterSpacing: 0.05 * 14), // tracking-wider
                cursorColor: DundaColors.primary,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.only(
                    left: 96, // pl-24
                    right: 16, // pr-4
                    top: 14,
                    bottom: 14,
                  ),
                  border: InputBorder.none,
                  hintText: '97X XXX XXX',
                  hintStyle: DundaTypography.bodyMd(
                    color: DundaColors.outline,
                  ).copyWith(letterSpacing: 0.05 * 14),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8), // gap-1.5 + pt-0.5
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
          child: Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 14,
                color: DundaColors.outline,
              ),
              const SizedBox(width: 6), // gap-1.5
              Expanded(
                child: Text(
                  'Data-saving bundles available on your network',
                  style: DundaTypography.bodySm(
                    color: DundaColors.outline,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20), // gap-5

        // Field 3: Create Password
        Text(
          'Create Password',
          style: DundaTypography.labelMd(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6), // gap-1.5
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48, // h-12
          decoration: BoxDecoration(
            color: _isPasswordFocused
                ? DundaColors.surfaceContainerHigh
                : DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(
                left: 14, // left-3.5
                child: IgnorePointer(
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: DundaColors.outline,
                  ),
                ),
              ),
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
                    left: 44, // pl-11
                    right: 48, // pr-12
                    top: 14,
                    bottom: 14,
                  ),
                  border: InputBorder.none,
                  hintText: '••••••••',
                  hintStyle: DundaTypography.bodyMd(
                    color: DundaColors.outline,
                  ),
                ),
              ),
              Positioned(
                right: 8, // right-2
                child: MouseRegion(
                  onEnter: (_) => setState(() => _isTogglePwdHovered = true),
                  onExit: (_) => setState(() => _isTogglePwdHovered = false),
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTapDown: (_) =>
                        setState(() => _isTogglePwdPressed = true),
                    onTapUp: (_) => setState(() => _isTogglePwdPressed = false),
                    onTapCancel: () =>
                        setState(() => _isTogglePwdPressed = false),
                    onTap: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 36, // w-9
                      height: 36, // h-9
                      decoration: BoxDecoration(
                        color: _isTogglePwdPressed
                            ? DundaColors.surfaceContainerHighest
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8), // rounded-lg
                      ),
                      alignment: Alignment.center,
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
            ],
          ),
        ),
        const SizedBox(height: 8), // gap-1.5 + pt-0.5

        // Minimalist Requirement Helper (`#passRuleDot` & `#passRuleText`)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 6, // w-1.5
                height: 6, // h-1.5
                decoration: BoxDecoration(
                  color: _isPasswordValidLength
                      ? DundaColors.primaryContainer
                      : DundaColors.outline,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6), // gap-1.5
              Text(
                'At least 8 characters',
                style: DundaTypography.bodySm(
                  color: _isPasswordValidLength
                      ? DundaColors.primary
                      : DundaColors.outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28), // gap-5 + pt-2

        // Terms Confirmation (`#termsCheck`)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2), // mt-1
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _termsAccepted = !_termsAccepted;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 16, // w-4
                    height: 16, // h-4
                    decoration: BoxDecoration(
                      color: _termsAccepted
                          ? DundaColors.primaryContainer
                          : DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(4), // rounded
                      border: _termsAccepted
                          ? null
                          : Border.all(
                              color: DundaColors.outline,
                              width: 1.5,
                            ),
                    ),
                    alignment: Alignment.center,
                    child: _termsAccepted
                        ? const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: DundaColors.onPrimaryContainer,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 10), // gap-2.5
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(height: 1.625), // leading-relaxed
                    children: [
                      const TextSpan(
                        text: "By signing up, you agree to Dunda's ",
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        recognizer: _termsRecognizer,
                        style: DundaTypography.bodySm(
                          color: DundaColors.secondary,
                        ).copyWith(height: 1.625),
                      ),
                      const TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Privacy Policy',
                        recognizer: _privacyRecognizer,
                        style: DundaTypography.bodySm(
                          color: DundaColors.secondary,
                        ).copyWith(height: 1.625),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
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
          const SizedBox(height: 16),
        ] else
          const SizedBox(height: 32), // gap-5 + pt-3

        // Primary Action Button (`Create Free Account`)
        MouseRegion(
          onEnter: (_) => setState(() => _isCreateBtnHovered = true),
          onExit: (_) => setState(() => _isCreateBtnHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isCreateBtnPressed = true),
            onTapUp: (_) => setState(() => _isCreateBtnPressed = false),
            onTapCancel: () => setState(() => _isCreateBtnPressed = false),
            onTap: _handleCreateAccount,
            child: AnimatedScale(
              scale: _isCreateBtnPressed ? 0.98 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 54, // h-[54px]
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: _isCreateBtnHovered
                          ? DundaColors.primaryContainer.withValues(alpha: 0.25)
                          : Colors.black.withValues(alpha: 0.30),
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
                        'Create Free Account',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // gap-2
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 22,
                      color: DundaColors.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 3. Clean Bottom Navigation Link (`Already have an account? Sign In`)
  Widget _buildBottomSignInLink() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 32, // pt-8
        bottom: 16, // pb-4
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          Text(
            'Already have an account? ',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          MouseRegion(
            onEnter: (_) => setState(() => _isSignInHovered = true),
            onExit: (_) => setState(() => _isSignInHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacementNamed('/login');
              },
              child: Text(
                'Sign In',
                style: DundaTypography.headlineMd(
                  color: DundaColors.secondary,
                ).copyWith(
                  fontWeight: FontWeight.w600,
                  decoration: _isSignInHovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: DundaColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignupPulseDot extends StatefulWidget {
  const _SignupPulseDot();

  @override
  State<_SignupPulseDot> createState() => _SignupPulseDotState();
}

class _SignupPulseDotState extends State<_SignupPulseDot>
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
        width: 8, // w-2
        height: 8, // h-2
        decoration: const BoxDecoration(
          color: DundaColors.primaryContainer,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Exact Zambian Flag Minimalist Micro SVG painter (`viewBox="0 0 18 12"`).
class _ZambianFlagMicroPainter extends CustomPainter {
  const _ZambianFlagMicroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 18.0;
    final sy = size.height / 12.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Green background (<rect fill="#198A00" height="12" width="18">)
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 18, 12),
      Paint()..color = const Color(0xFF198A00),
    );

    // Red stripe (<rect fill="#DE2010" height="8" width="2" x="12" y="4">)
    canvas.drawRect(
      const Rect.fromLTWH(12, 4, 2, 8),
      Paint()..color = const Color(0xFFDE2010),
    );

    // Black stripe (<rect fill="#000000" height="8" width="2" x="14" y="4">)
    canvas.drawRect(
      const Rect.fromLTWH(14, 4, 2, 8),
      Paint()..color = const Color(0xFF000000),
    );

    // Orange stripe (<rect fill="#EF7D00" height="8" width="2" x="16" y="4">)
    canvas.drawRect(
      const Rect.fromLTWH(16, 4, 2, 8),
      Paint()..color = const Color(0xFFEF7D00),
    );

    // Eagle diamond (<path d="M15 1.5L16.5 2.5L15 3.5L13.5 2.5Z" fill="#EF7D00">)
    final eaglePath = Path()
      ..moveTo(15.0, 1.5)
      ..lineTo(16.5, 2.5)
      ..lineTo(15.0, 3.5)
      ..lineTo(13.5, 2.5)
      ..close();
    canvas.drawPath(eaglePath, Paint()..color = const Color(0xFFEF7D00));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
