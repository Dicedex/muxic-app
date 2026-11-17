import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';

class DundaPrivacyPolicyScreen extends StatefulWidget {
  const DundaPrivacyPolicyScreen({super.key});

  @override
  State<DundaPrivacyPolicyScreen> createState() =>
      _DundaPrivacyPolicyScreenState();
}

class _DundaPrivacyPolicyScreenState extends State<DundaPrivacyPolicyScreen> {
  // Accordion open states: Section 1 starts open (`open=""`), Sections 2-6 closed
  final List<bool> _accordionOpen = [true, false, false, false, false, false];

  bool _isCloseHovered = false;
  bool _isWhatsAppDpoPressed = false;
  bool _isDownloadCertPressed = false;
  bool _isExportJsonPressed = false;
  bool _isRequestPurgePressed = false;

  void _toggleAccordion(int index) {
    setState(() {
      _accordionOpen[index] = !_accordionOpen[index];
    });
  }

  void _showStatutoryDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: DundaColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: DundaColors.outlineVariant.withValues(alpha: 0.40),
          ),
        ),
        title: Text(
          title,
          style: DundaTypography.headlineMd(color: DundaColors.primary),
        ),
        content: Text(
          message,
          style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: DundaTypography.labelMd(
                color: DundaColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          // Fixed backdrop blur overlay (`fixed inset-0 bg-surface-container-lowest/80 backdrop-blur-md pointer-events-none z-0`)
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: DundaColors.surfaceContainerLowest
                      .withValues(alpha: 0.80),
                ),
              ),
            ),
          ),

          // Scrollable Sheet Content (`relative z-10 flex flex-col flex-1 min-h-screen mt-space-2xl bg-surface-container rounded-t-xl shadow-[0_12px_32px_-4px_rgba(0,230,118,0.25)]`)
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: mediaQuery.size.height,
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 32), // mt-space-2xl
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sheet drag handle (`w-full flex justify-center pt-space-sm pb-space-xs`)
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

                      // Main Container (`flex-1 flex flex-col relative w-full px-gutter pt-16 pb-safe bg-surface-container`)
                      Padding(
                        padding: EdgeInsets.only(
                          left: 16, // px-gutter
                          right: 16,
                          top: 64, // pt-16
                          bottom: bottomPadding + 64, // pb-safe + pb-16
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Document Meta Banner
                            _buildTopDocumentMetaBanner(),

                            // Quick Meta Pills Ribbon
                            _buildQuickMetaPillsRibbon(),

                            // Quick Summary Card (Executive TL;DR)
                            _buildExecutiveTldrCard(),

                            // Interactive Search / Filter Anchor
                            _buildLegalProvisionsHeader(),

                            // Accordion Sections Stack (`#privacy-accordions`)
                            _buildPrivacyAccordionsStack(),

                            // DPO Regulatory & Physical Contact Box
                            _buildDpoContactBox(),

                            // Statutory Data Control Actions
                            _buildStatutoryDataControlsSection(),

                            // Bottom Encryption & Trust Seal
                            _buildBottomEncryptionTrustSeal(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Fixed Top Header (`fixed top-0 inset-x-0 z-50 bg-surface-container/90 backdrop-blur-xl pt-safe shadow-[0_1px_8px_rgba(0,0,0,0.04)]`)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedTopHeader(topPadding),
          ),
        ],
      ),
    );
  }

  /// Fixed Top Header (`<header class="fixed top-0 inset-x-0 z-50 bg-surface-container/90 backdrop-blur-xl pt-safe shadow-[0_1px_8px_rgba(0,0,0,0.04)]">`)
  Widget _buildFixedTopHeader(double topPadding) {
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
                  MouseRegion(
                    onEnter: (_) => setState(() => _isCloseHovered = true),
                    onExit: (_) => setState(() => _isCloseHovered = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context)
                              .pushReplacementNamed('/settings');
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 44, // w-11
                        height: 44, // h-11
                        decoration: const BoxDecoration(
                          color: DundaColors.surfaceContainerHigh,
                          shape: BoxShape.circle,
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

                  // Title (`Share Lyric Card` per shared HTML header)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, // px-space-sm
                      ),
                      child: Text(
                        'Share Lyric Card',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(letterSpacing: -0.025 * 18),
                      ),
                    ),
                  ),

                  // Right Avatar Icon (`w-8 h-8 rounded-full bg-primary`)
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

  /// Top Document Meta Banner
  Widget _buildTopDocumentMetaBanner() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 4, // pt-space-xs
        bottom: 12, // pb-space-md
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Act No. 3 of 2021 Compliant Pill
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
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 15,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Text(
                      'ZAMBIA DATA PROTECTION',
                      style: DundaTypography.labelSm(
                        color: DundaColors.primary,
                        letterSpacing: 0.05 * 10,
                      ),
                    ),
                  ],
                ),
              ),

              // Lusaka, ZM
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Text(
                    'Lusaka, ZM',
                    style: DundaTypography.labelMd(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Title & Subtitle
          Text(
            'Privacy Policy & Data Protection',
            style: DundaTypography.headlineLg(
              color: DundaColors.onSurface,
            ).copyWith(letterSpacing: -0.025 * 22),
          ),
          const SizedBox(height: 2), // mt-0.5
          Text(
            'How we keep your personal info, saved songs, and Mobile Money details safe when you use Dunda in Zambia.',
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Quick Meta Pills Ribbon
  Widget _buildQuickMetaPillsRibbon() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8), // pb-space-sm
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _buildMetaPill(
              icon: Icons.calendar_month_outlined,
              iconColor: DundaColors.primary,
              prefix: 'Effective: ',
              value: '15 Mar 2025',
            ),
            const SizedBox(width: 4), // gap-space-xs
            _buildMetaPill(
              icon: Icons.shield_outlined,
              iconColor: DundaColors.secondary,
              prefix: 'Ver: ',
              value: 'v2.4 (Lusaka)',
            ),
            const SizedBox(width: 4), // gap-space-xs
            _buildMetaPill(
              icon: Icons.account_balance_outlined,
              iconColor: DundaColors.primary,
              prefix: 'Reg: ',
              value: 'ODPC ZM/2024/0981',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaPill({
    required IconData icon,
    required Color iconColor,
    required String prefix,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8, // px-space-sm
        vertical: 6, // py-1.5
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
          const SizedBox(width: 6), // gap-1.5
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Quick Summary Card (Executive TL;DR)
  Widget _buildExecutiveTldrCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // mb-space-lg
      child: Container(
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Bottom-Right Glow Orb (`absolute -right-6 -bottom-6 w-32 h-32 rounded-full bg-primary/10 blur-2xl`)
            Positioned(
              right: -24, // -right-6
              bottom: -24, // -bottom-6
              child: IgnorePointer(
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    width: 128, // w-32
                    height: 128, // h-32
                    decoration: BoxDecoration(
                      color: DundaColors.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16), // p-space-lg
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
                            _PrivacyPulseDot(
                              child: Container(
                                width: 8, // w-2
                                height: 8, // h-2
                                decoration: const BoxDecoration(
                                  color: DundaColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4), // gap-space-xs
                            Flexible(
                              child: Text(
                                'QUICK SUMMARY',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelSm(
                                  color: DundaColors.primary,
                                  letterSpacing: 0.05 * 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '60-Sec Summary',
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12), // mb-space-sm + pt-space-xs

                  // 2x2 Grid (`grid grid-cols-2 gap-space-sm`)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.block_rounded,
                            accentColor: DundaColors.primary,
                            title: 'We Never Sell Your Info',
                            description:
                                'We never sell or share your phone number or listening history with advertisers.',
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.sd_card_outlined,
                            accentColor: DundaColors.primary,
                            title: 'Saved Songs',
                            description:
                                'Songs saved on your phone or SD card stay private and locked to your device.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8), // gap-space-sm
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.lock_reset_rounded,
                            accentColor: DundaColors.secondary,
                            title: 'We Never Save Your PIN',
                            description:
                                'Your MTN MoMo, Airtel Money, and Zamtel PINs or codes are never saved by Dunda.',
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.public_rounded,
                            accentColor: DundaColors.primary,
                            title: 'Stored in Southern Africa',
                            description:
                                'Your account details are kept safely in certified Southern African centres.',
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
    );
  }

  Widget _buildTldrTile({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(8), // p-space-sm
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8), // rounded-lg
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: accentColor,
              ),
              const SizedBox(width: 6), // gap-1.5
              Expanded(
                child: Text(
                  title,
                  style: DundaTypography.headlineMd(
                    color: accentColor,
                  ).copyWith(
                    fontSize: 13,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4), // gap-1
          Text(
            description,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(
              fontSize: 11,
              height: 16 / 11, // leading-4
            ),
          ),
        ],
      ),
    );
  }

  /// Interactive Search / Filter Anchor
  Widget _buildLegalProvisionsHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4, // px-1
        right: 4,
        bottom: 8, // mb-space-sm
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Privacy Details & Rules',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.headlineMd(
                color: DundaColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '6 Topics',
            style: DundaTypography.labelMd(
              color: DundaColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Accordion Sections Stack (`#privacy-accordions`)
  Widget _buildPrivacyAccordionsStack() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24), // mb-space-xl
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section 1: Scope & Zambia Statutory Mandate
          _buildAccordionCard(
            index: 0,
            number: '01',
            title: 'Zambia Privacy Rules',
            subtitle: 'Zambia Data Protection Act',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RichText(
                  text: TextSpan(
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13, height: 1.625),
                    children: [
                      const TextSpan(
                        text:
                            'Dunda follows the laws of Zambia, including the ',
                      ),
                      TextSpan(
                        text:
                            'Data Protection Act No. 3 of 2021 of the Laws of Zambia',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 13,
                          height: 1.625,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: ' and regulatory guidelines established by the ',
                      ),
                      TextSpan(
                        text:
                            'Zambia Information and Communications Technology Authority (ZICTA)',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 13,
                          height: 1.625,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: ' and the '),
                      TextSpan(
                        text: 'Independent Broadcasting Authority (IBA)',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 13,
                          height: 1.625,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
                const SizedBox(height: 8), // gap-space-sm
                Container(
                  padding: const EdgeInsets.all(8), // p-space-sm
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.gavel_rounded,
                          size: 18,
                          color: DundaColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Expanded(
                        child: Text(
                          'Why we use your info: Only when you agree to use Dunda, pay for a pass, or tune into live radio.',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Section 2: Data Categories Collected
          _buildAccordionCard(
            index: 1,
            number: '02',
            title: 'What Info We Collect',
            subtitle: 'Phone Number, Device & Network Speed',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'To help you find music and listen to live FM radio smoothly, Dunda only collects basic info:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8), // gap-space-sm
                _buildBulletItem(
                  boldPrefix: 'Phone Number:',
                  text:
                      ' Your mobile number so you can sign in and pay with MTN MoMo, Airtel Money, or Zamtel Kwacha.',
                ),
                const SizedBox(height: 8), // gap-2
                _buildBulletItem(
                  boldPrefix: 'Device Lock:',
                  text:
                      ' Keeps your offline songs tied safely to your phone or SD card.',
                ),
                const SizedBox(height: 8), // gap-2
                _buildBulletItem(
                  boldPrefix: 'Network Speed:',
                  text:
                      ' Checks your signal (2G / 3G / 4G / 5G) to keep music playing smoothly without using too much data.',
                ),
                const SizedBox(height: 8), // gap-space-sm
                Container(
                  padding: const EdgeInsets.all(8), // p-space-sm
                  decoration: BoxDecoration(
                    color: DundaColors.errorContainer.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.health_and_safety_outlined,
                          size: 18,
                          color: DundaColors.error,
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Expanded(
                        child: Text(
                          'Our Promise: Dunda NEVER asks for, sees, or saves your Mobile Money PIN or one-time codes.',
                          style: DundaTypography.bodySm(
                            color: DundaColors.error,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Section 3: Offline Vault & Micro-SD Privacy
          _buildAccordionCard(
            index: 2,
            number: '03',
            title: 'Saved Songs & SD Card Privacy',
            subtitle: 'Saved on Your Phone Only',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RichText(
                  text: TextSpan(
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13, height: 1.625),
                    children: [
                      const TextSpan(text: 'Songs downloaded into your '),
                      TextSpan(
                        text: 'Dunda Saved Music',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 13,
                          height: 1.625,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ' are locked safely on your phone or SD card so only Dunda can play them.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8), // gap-space-sm
                Text(
                  'Dunda never looks at your personal photos, WhatsApp voice notes, call recordings, or documents. When your offline pass ends, saved songs are cleared safely.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Section 4: Mobile Money & Carrier Zero-Rating
          _buildAccordionCard(
            index: 3,
            number: '04',
            title: 'Mobile Money & Data-Free Rules',
            subtitle: 'MTN, Airtel & Bank of Zambia Rules',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'When you buy a daily or weekly pass using MTN Mobile Money, Airtel Money, or Zamtel, your payment goes safely through approved Bank of Zambia payment partners.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8), // gap-space-sm
                RichText(
                  text: TextSpan(
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13, height: 1.625),
                    children: [
                      const TextSpan(text: 'Under '),
                      TextSpan(
                        text:
                            'Bank of Zambia Anti-Money Laundering & Counter-Terrorist Financing directives',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 13,
                          height: 1.625,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ', payment records are kept safely for 7 years as required by law, and then permanently removed.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Section 5: Live Studio FM & Call-In Logs
          _buildAccordionCard(
            index: 4,
            number: '05',
            title: 'Live Radio & Shoutout Messages',
            subtitle: 'WhatsApp Radio Desk • Kept 30 Days',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Messages you send to live radio shows (WhatsApp song requests, shoutouts, and studio chat) are only seen by the radio presenter and studio team.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8), // gap-space-sm
                Text(
                  'Radio chat and call-in messages are automatically deleted after 30 days.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Section 6: Your Statutory Consumer Rights
          _buildAccordionCard(
            index: 5,
            number: '06',
            title: 'Your Rights',
            subtitle: 'See, Download, or Delete Your Info',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Under Zambia\'s Data Protection Act, you are always in control of your personal info:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 12), // gap-space-sm + pt-1
                _buildConsumerRightRow(
                  label: 'Download My Info',
                  actionLabel: 'Get Copy',
                  actionColor: DundaColors.primary,
                  onTap: () => _showStatutoryDialog(
                    'Download Your Info',
                    'Getting a copy of your personal info ready...',
                  ),
                ),
                const SizedBox(height: 8), // gap-2
                _buildConsumerRightRow(
                  label: "Right to Erasure ('Delete My Info')",
                  actionLabel: 'Clear All',
                  actionColor: DundaColors.error,
                  onTap: () => _showStatutoryDialog(
                    'Delete Saved Songs & History',
                    'Clearing your saved songs and listening history...',
                  ),
                ),
                const SizedBox(height: 8), // gap-2
                _buildConsumerRightRow(
                  label: 'Right to Complain to ODPC',
                  actionLabel: 'Statutory Desk',
                  actionColor: DundaColors.secondary,
                  onTap: () => _showStatutoryDialog(
                    'Office of the Data Protection Commissioner',
                    'Filing channel: Office of the Data Protection Commissioner (ODPC Zambia) • Reg: ODPC ZM/2024/0981.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccordionCard({
    required int index,
    required String number,
    required String title,
    required String subtitle,
    required Widget body,
  }) {
    final isOpen = _accordionOpen[index];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: isOpen
            ? DundaColors.surfaceContainer
            : DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Header
          GestureDetector(
            onTap: () => _toggleAccordion(index),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32, // w-8
                        height: 32, // h-8
                        decoration: BoxDecoration(
                          color: isOpen
                              ? DundaColors.primary
                              : DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          number,
                          style: DundaTypography.headlineMd(
                            color: isOpen
                                ? DundaColors.onPrimary
                                : DundaColors.primary,
                          ).copyWith(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 12), // gap-space-md
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                              ),
                            ),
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
                ),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: 24,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Accordion Body
          if (isOpen)
            Padding(
              padding: const EdgeInsets.only(top: 12), // pt-space-md
              child: body,
            ),
        ],
      ),
    );
  }

  Widget _buildBulletItem({
    required String boldPrefix,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: DundaColors.primary,
          ),
        ),
        const SizedBox(width: 8), // gap-2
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

  Widget _buildConsumerRightRow({
    required String label,
    required String actionLabel,
    required Color actionColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8), // p-space-sm
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurface,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              actionLabel,
              style: DundaTypography.labelMd(
                color: actionColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// DPO Regulatory & Physical Contact Box
  Widget _buildDpoContactBox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // mb-space-lg
      child: Container(
        padding: const EdgeInsets.all(16), // p-space-lg
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.badge_outlined,
                  size: 20,
                  color: DundaColors.primary,
                ),
                const SizedBox(width: 4), // gap-space-xs
                Expanded(
                  child: Text(
                    'Privacy Help Desk',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8), // mb-space-sm
            Text(
              'For any questions about your privacy or to ask for a copy of your info:',
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12), // mb-space-md

            // Contact Address Card
            Container(
              padding: const EdgeInsets.all(12), // p-space-md
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8), // rounded-lg
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.mail_outline_rounded,
                        size: 16,
                        color: DundaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                      Text(
                        'dpo@dunda.co.zm',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.primary,
                        ).copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // gap-space-xs + pt-1
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 16,
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                      Expanded(
                        child: Text(
                          'Stand 4421, Great East Road, Rhodes Park, Lusaka, Zambia',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(
                            fontSize: 12,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12), // mb-space-md

            // Contact Action Buttons
            GestureDetector(
              onTapDown: (_) => setState(() => _isWhatsAppDpoPressed = true),
              onTapUp: (_) => setState(() => _isWhatsAppDpoPressed = false),
              onTapCancel: () => setState(() => _isWhatsAppDpoPressed = false),
              onTap: () => _showStatutoryDialog(
                'WhatsApp DPO Desk',
                'Connecting to Dunda DPO Privacy Desk on WhatsApp (+260 96 000 DUNDA)...',
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-space-md
                  vertical: 10, // py-2.5
                ),
                decoration: BoxDecoration(
                  color: _isWhatsAppDpoPressed
                      ? DundaColors.surfaceBright
                      : DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.chat_outlined,
                      size: 18,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'WhatsApp Help Desk (+260 96 000 DUNDA)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4), // gap-space-xs
            GestureDetector(
              onTapDown: (_) => setState(() => _isDownloadCertPressed = true),
              onTapUp: (_) => setState(() => _isDownloadCertPressed = false),
              onTapCancel: () => setState(() => _isDownloadCertPressed = false),
              onTap: () => _showStatutoryDialog(
                'ODPC Certificate (PDF)',
                'Downloading Official ODPC Registration Certificate (Reg: ODPC ZM/2024/0981)...',
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-space-md
                  vertical: 10, // py-2.5
                ),
                decoration: BoxDecoration(
                  color: _isDownloadCertPressed
                      ? DundaColors.surfaceContainerHigh
                      : DundaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.download_for_offline_outlined,
                      size: 18,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'Download Registration Certificate (PDF)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Statutory Data Control Actions (`Data Subject Controls`)
  Widget _buildStatutoryDataControlsSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // mb-space-lg
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Manage Your Info',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'QUICK ACTIONS',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Button 1: Export My Data Archive (JSON)
          GestureDetector(
            onTapDown: (_) => setState(() => _isExportJsonPressed = true),
            onTapUp: (_) => setState(() => _isExportJsonPressed = false),
            onTapCancel: () => setState(() => _isExportJsonPressed = false),
            onTap: () => _showStatutoryDialog(
              'Download My Info',
              'Getting a copy of your personal info ready...',
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: 16, // px-space-lg
                vertical: 12, // py-3
              ),
              decoration: BoxDecoration(
                color: _isExportJsonPressed
                    ? DundaColors.surfaceBright
                    : DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.file_download_outlined,
                          size: 20,
                          color: DundaColors.primary,
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Flexible(
                          child: Text(
                            'Download My Info',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Button 2: Request Purge & Account Deletion
          GestureDetector(
            onTapDown: (_) => setState(() => _isRequestPurgePressed = true),
            onTapUp: (_) => setState(() => _isRequestPurgePressed = false),
            onTapCancel: () => setState(() => _isRequestPurgePressed = false),
            onTap: () => _showStatutoryDialog(
              'Delete My Account & Saved Songs',
              'This will permanently delete your @chileshe_zed account and remove all saved offline songs.',
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: 16, // px-space-lg
                vertical: 12, // py-3
              ),
              decoration: BoxDecoration(
                color: DundaColors.errorContainer.withValues(
                  alpha: _isRequestPurgePressed ? 0.30 : 0.20,
                ),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_forever_outlined,
                          size: 20,
                          color: DundaColors.error,
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Flexible(
                          child: Text(
                            'Delete My Account & Saved Songs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 18,
                    color: DundaColors.error,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Encryption & Trust Seal
  Widget _buildBottomEncryptionTrustSeal() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8), // py-space-sm
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: DundaColors.primary,
              ),
              const SizedBox(width: 6), // gap-1.5
              Flexible(
                child: Text(
                  'Private & Safe • Saved Songs Stay on Your Phone',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // gap-1.5
          Text(
            'REPUBLIC OF ZAMBIA • MINISTRY OF TECHNOLOGY & SCIENCE',
            textAlign: TextAlign.center,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurfaceVariant,
              letterSpacing: 0.05 * 10,
            ).copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPulseDot extends StatefulWidget {
  final Widget child;

  const _PrivacyPulseDot({required this.child});

  @override
  State<_PrivacyPulseDot> createState() => _PrivacyPulseDotState();
}

class _PrivacyPulseDotState extends State<_PrivacyPulseDot>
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
      child: widget.child,
    );
  }
}
