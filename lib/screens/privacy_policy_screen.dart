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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      'ACT NO. 3 OF 2021 COMPLIANT',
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
            'Statutory consumer privacy and cryptographic offline vault rights for Dunda music & live FM studio broadcast listeners across Zambia.',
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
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
                          Text(
                            'EXECUTIVE PRIVACY TL;DR',
                            style: DundaTypography.labelSm(
                              color: DundaColors.primary,
                              letterSpacing: 0.05 * 10,
                            ),
                          ),
                        ],
                      ),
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
                            title: 'Zero Data Sale',
                            description:
                                'We never auction, broker, or sell personal identifiers or listening logs to third-party ad networks.',
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.sd_card_outlined,
                            accentColor: DundaColors.primary,
                            title: 'Offline Vault',
                            description:
                                'Tracks saved on your phone or Micro-SD card are locally encrypted with device-bound keys.',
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
                            title: 'Zero PIN Storage',
                            description:
                                'MTN MoMo, Airtel Money, and Zamtel PINs or OTPs never touch our internal database.',
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: _buildTldrTile(
                            icon: Icons.public_rounded,
                            accentColor: DundaColors.primary,
                            title: 'SADC Residency',
                            description:
                                'Core audio ledgers and user vaults reside in certified Southern African cloud datacenters.',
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
          Text(
            'Legal Provisions & Policy',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ),
          ),
          Text(
            '6 Articles',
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
            title: 'Scope & Zambia Statutory Mandate',
            subtitle: 'Act No. 3 of 2021 • ZICTA Telemetry',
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
                            'Dunda Technologies Ltd operates in direct compliance with the ',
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
                          'Lawful basis: Processing is governed by your affirmative consent upon launching audio playback, fulfillment of carrier subscription agreements, and legitimate public safety transmission parameters.',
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
            title: 'Data Categories Collected',
            subtitle: 'MoMo Numbers, Device Hash & Diagnostics',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'To deliver seamless music discovery and high-fidelity local FM broadcasts, Dunda processes strictly bounded technical telemetry:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8), // gap-space-sm
                _buildBulletItem(
                  boldPrefix: 'Mobile Identity:',
                  text:
                      ' MSISDN phone number for subscription authentication across MTN MoMo, Airtel Money, and Zamtel Kwacha.',
                ),
                const SizedBox(height: 8), // gap-2
                _buildBulletItem(
                  boldPrefix: 'Hardware Vault Keys:',
                  text:
                      ' Pseudonymized device fingerprints used to securely bind cached audio to your internal phone memory or Micro-SD card slot.',
                ),
                const SizedBox(height: 8), // gap-2
                _buildBulletItem(
                  boldPrefix: 'Network Diagnostics:',
                  text:
                      ' Carrier bandwidth telemetry (2G / 3G / 4G / 5G speeds) to automatically adjust stream compression between 32kbps Ultra-Lite and 320kbps HQ Lossless.',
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
                          'Strict Guarantee: Dunda NEVER prompts for, transmits, captures, or retains your 4-digit or 6-digit Mobile Money PINs or carrier one-time passwords (OTP).',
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
            title: 'Offline Vault & Micro-SD Privacy',
            subtitle: 'Zero Cloud Upload • Local Storage Only',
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
                        text: 'Dunda Stash Vault',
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
                            ' are encapsulated using ChaCha20-Poly1305 hardware encryption. The audio files stay strictly on your local device or mounted Micro-SD card.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8), // gap-space-sm
                Text(
                  'Dunda does not scan personal photos, external WhatsApp voice notes, call recordings, or documents stored on your storage volume. When your offline license expires or is revoked, the cached audio cache automatically zeros out without telemetry leakage.',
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
            title: 'Mobile Money & Carrier Zero-Rating',
            subtitle: 'MTN, Airtel & Bank of Zambia Rules',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'When you activate daily or weekly streaming bundles via MTN Mobile Money, Airtel Money, or Zamtel, your transaction is processed through Bank of Zambia certified payment gateways using single-use cryptographic tokens.',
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
                            ', payment ledger hashes are kept in secure immutable cold storage for exactly 7 years, after which they are irreversibly purged.',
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
            title: 'Live Studio FM & Call-In Logs',
            subtitle: 'WhatsApp Studio Desk • 30-Day TTL',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Interactions sent to live radio presenters (WhatsApp song requests, voice shoutouts, and studio live chat) are visible only to the active broadcast deck engineer and on-air host.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8), // gap-space-sm
                Text(
                  'Broadcast call logs and moderation queues carry a strict 30-day ephemeral Time-To-Live (TTL). After 30 calendar days, studio logs are permanently deleted from active console servers.',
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
            title: 'Your Statutory Consumer Rights',
            subtitle: 'Right of Access, Erasure & Portability',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Under Section 48 through 55 of the Zambia Data Protection Act No. 3 of 2021, you retain unconditional control over your personal data:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 12), // gap-space-sm + pt-1
                _buildConsumerRightRow(
                  label: 'Right of Access & Portability',
                  actionLabel: 'Export JSON',
                  actionColor: DundaColors.primary,
                  onTap: () => _showStatutoryDialog(
                    'Export JSON Archive',
                    'Preparing your encrypted JSON data portability archive under Section 51 of Act No. 3 of 2021...',
                  ),
                ),
                const SizedBox(height: 8), // gap-2
                _buildConsumerRightRow(
                  label: "Right to Erasure ('Be Forgotten')",
                  actionLabel: 'Zero Vault',
                  actionColor: DundaColors.error,
                  onTap: () => _showStatutoryDialog(
                    'Right to Erasure (Zero Vault)',
                    'Initiating cryptographic zero-out of local offline vault keys and personal listening records...',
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
                Text(
                  'Data Protection Officer (DPO)',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8), // mb-space-sm
            Text(
              'For statutory inquiries, data portability requests, or to challenge processing under Act No. 3 of 2021:',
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
                    Text(
                      'WhatsApp DPO Desk (+260 96 000 DUNDA)',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w600,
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
                    Text(
                      'Download Official ODPC Certificate (PDF)',
                      style: DundaTypography.labelMd(
                        color: DundaColors.primary,
                        fontWeight: FontWeight.w600,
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
                Text(
                  'Data Subject Controls',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ),
                ),
                Text(
                  'INSTANT EXECUTION',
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
              'Export My Data Archive (JSON)',
              'Generating your machine-readable JSON data archive under Act No. 3 of 2021...',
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
                  Row(
                    children: [
                      const Icon(
                        Icons.file_download_outlined,
                        size: 20,
                        color: DundaColors.primary,
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Text(
                        'Export My Data Archive (JSON)',
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ],
                  ),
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
              'Request Purge & Account Deletion',
              'This action schedules permanent erasure of your @chileshe_zed profile and zeroes all local Dunda Stash Vault keys.',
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
                  Row(
                    children: [
                      const Icon(
                        Icons.delete_forever_outlined,
                        size: 20,
                        color: DundaColors.error,
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Text(
                        'Request Purge & Account Deletion',
                        style: DundaTypography.titleSm(
                          color: DundaColors.error,
                        ),
                      ),
                    ],
                  ),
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
              Text(
                '256-Bit TLS • Zero-Knowledge Offline Vault',
                style: DundaTypography.labelMd(
                  color: DundaColors.onSurfaceVariant,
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
