import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/legal_document_widgets.dart';

class DundaPrivacyPolicyScreen extends StatefulWidget {
  const DundaPrivacyPolicyScreen({super.key});

  @override
  State<DundaPrivacyPolicyScreen> createState() =>
      _DundaPrivacyPolicyScreenState();
}

class _DundaPrivacyPolicyScreenState extends State<DundaPrivacyPolicyScreen> {
  // Section 1 starts open, Sections 2-6 closed
  final List<bool> _accordionOpen = [true, false, false, false, false, false];

  bool _isWhatsAppDpoPressed = false;
  bool _isDownloadCertPressed = false;
  bool _isExportJsonPressed = false;
  bool _isRequestPurgePressed = false;

  void _toggleAccordion(int index) {
    setState(() {
      _accordionOpen[index] = !_accordionOpen[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    return DundaLegalDocumentShell(
      headerTitle: 'Privacy Policy',
      fallbackRoute: '/profile',
      trustLabel: 'Private & Safe • Saved Songs Stay on Your Phone',
      trustSublabel: 'DUNDA GLOBAL • PRIVACY & COMPLIANCE',
      children: [
        const DundaLegalMetaBanner(
          badgeText: 'GLOBAL DATA PROTECTION',
          badgeIcon: Icons.verified_user_rounded,
          categoryLabel: 'Privacy & Safety',
          categoryIcon: Icons.location_on_outlined,
          title: 'Privacy Policy & Data Protection',
          subtitle:
              'How we keep your personal info, saved songs, and payment details safe when you use Dunda.',
        ),
        _buildQuickMetaPillsRibbon(),
        const DundaLegalSummaryCard(
          eyebrow: 'QUICK SUMMARY',
          durationLabel: '60-Sec Summary',
          tiles: [
            DundaLegalSummaryTileData(
              icon: Icons.block_rounded,
              title: 'We Never Sell Your Info',
              description:
                  'We never sell or share your phone number or listening history with advertisers.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.sd_card_outlined,
              title: 'Saved Songs',
              description:
                  'Songs saved on your phone or SD card stay private and locked to your device.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.lock_reset_rounded,
              title: 'We Never Save Your PIN',
              description:
                  'Your MTN MoMo, Airtel Money, and Zamtel PINs or codes are never saved by Dunda.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.public_rounded,
              title: 'Stored in Southern Africa',
              description:
                  'Your account details are kept safely in certified Southern African centres.',
            ),
          ],
        ),
        const DundaLegalSectionHeader(
          title: 'Privacy Details & Rules',
          trailing: '6 Topics',
        ),
        _buildPrivacyAccordionsStack(),
        _buildDpoContactBox(),
        _buildStatutoryDataControlsSection(),
      ],
    );
  }

  Widget _buildQuickMetaPillsRibbon() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: BouncingScrollPhysics(),
        child: Row(
          children: [
            DundaLegalMetaPill(
              icon: Icons.calendar_month_outlined,
              prefix: 'Effective: ',
              value: '15 Mar 2025',
            ),
            SizedBox(width: 6),
            DundaLegalMetaPill(
              icon: Icons.shield_outlined,
              prefix: 'Ver: ',
              value: 'v2.4',
            ),
            SizedBox(width: 6),
            DundaLegalMetaPill(
              icon: Icons.account_balance_outlined,
              prefix: 'Reg: ',
              value: 'ODPC ZM/2024/0981',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyAccordionsStack() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DundaLegalAccordionCard(
            number: '01',
            title: 'Global Privacy Rules',
            subtitle: 'International Data Protection',
            isOpen: _accordionOpen[0],
            onTap: () => _toggleAccordion(0),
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
                            'Dunda follows international data protection laws, including ',
                      ),
                      TextSpan(
                        text:
                            'applicable Data Protection & Privacy Regulations',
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
                        text: 'relevant Communications & Privacy Authorities',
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
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DundaColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: DundaColors.surfaceDim.withValues(alpha: 0.75),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.gavel_rounded,
                          size: 18,
                          color: DundaColors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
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
          const SizedBox(height: 10),
          DundaLegalAccordionCard(
            number: '02',
            title: 'What Info We Collect',
            subtitle: 'Phone Number, Device & Network Speed',
            isOpen: _accordionOpen[1],
            onTap: () => _toggleAccordion(1),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'To help you find music and listen to live FM radio smoothly, Dunda only collects basic info:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8),
                const DundaLegalBulletItem(
                  boldPrefix: 'Phone Number:',
                  text:
                      ' Your mobile number so you can sign in and pay with MTN MoMo, Airtel Money, or Zamtel Kwacha.',
                ),
                const SizedBox(height: 8),
                const DundaLegalBulletItem(
                  boldPrefix: 'Device Lock:',
                  text:
                      ' Keeps your offline songs tied safely to your phone or SD card.',
                ),
                const SizedBox(height: 8),
                const DundaLegalBulletItem(
                  boldPrefix: 'Network Speed:',
                  text:
                      ' Checks your signal (2G / 3G / 4G / 5G) to keep music playing smoothly without using too much data.',
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DundaColors.errorContainer.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10),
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
                      const SizedBox(width: 8),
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
          const SizedBox(height: 10),
          DundaLegalAccordionCard(
            number: '03',
            title: 'Saved Songs & SD Card Privacy',
            subtitle: 'Saved on Your Phone Only',
            isOpen: _accordionOpen[2],
            onTap: () => _toggleAccordion(2),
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
                const SizedBox(height: 8),
                Text(
                  'Dunda never looks at your personal photos, WhatsApp voice notes, call recordings, or documents. When your offline pass ends, saved songs are cleared safely.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          DundaLegalAccordionCard(
            number: '04',
            title: 'Mobile Money & Data-Free Rules',
            subtitle: 'Mobile Money & Card Payment Rules',
            isOpen: _accordionOpen[3],
            onTap: () => _toggleAccordion(3),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'When you buy a daily or weekly pass using mobile money or card, your payment goes safely through approved payment partners.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13, height: 1.625),
                    children: [
                      const TextSpan(text: 'Under '),
                      TextSpan(
                        text:
                            'international Anti-Money Laundering & Counter-Terrorist Financing directives',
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
          const SizedBox(height: 10),
          DundaLegalAccordionCard(
            number: '05',
            title: 'Live Radio & Shoutout Messages',
            subtitle: 'WhatsApp Radio Desk • Kept 30 Days',
            isOpen: _accordionOpen[4],
            onTap: () => _toggleAccordion(4),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Messages you send to live radio shows (WhatsApp song requests, shoutouts, and studio chat) are only seen by the radio presenter and studio team.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 8),
                Text(
                  'Radio chat and call-in messages are automatically deleted after 30 days.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          DundaLegalAccordionCard(
            number: '06',
            title: 'Your Rights',
            subtitle: 'See, Download, or Delete Your Info',
            isOpen: _accordionOpen[5],
            onTap: () => _toggleAccordion(5),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Under global data protection standards, you are always in control of your personal info:',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
                const SizedBox(height: 12),
                _buildConsumerRightRow(
                  label: 'Download My Info',
                  actionLabel: 'Get Copy',
                  actionColor: DundaColors.onSurface,
                  onTap: () => showLegalInfoDialog(
                    context,
                    title: 'Download Your Info',
                    message: 'Getting a copy of your personal info ready...',
                  ),
                ),
                const SizedBox(height: 8),
                _buildConsumerRightRow(
                  label: "Right to Erasure ('Delete My Info')",
                  actionLabel: 'Clear All',
                  actionColor: DundaColors.error,
                  onTap: () => showLegalInfoDialog(
                    context,
                    title: 'Delete Saved Songs & History',
                    message:
                        'Clearing your saved songs and listening history...',
                  ),
                ),
                const SizedBox(height: 8),
                _buildConsumerRightRow(
                  label: 'Right to Complain to ODPC',
                  actionLabel: 'Statutory Desk',
                  actionColor: DundaColors.onSurface,
                  onTap: () => showLegalInfoDialog(
                    context,
                    title: 'Office of the Data Protection Commissioner',
                    message:
                        'Filing channel: Dunda Privacy & Data Protection Office • Reg: DP-GLOBAL-2024/0981.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: DundaColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.75),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              actionLabel,
              style: DundaTypography.labelMd(
                color: actionColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDpoContactBox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.8),
          ),
          boxShadow: DundaElevation.cardLow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.badge_outlined,
                  size: 20,
                  color: DundaColors.onSurface,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Privacy Help Desk',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'For any questions about your privacy or to ask for a copy of your info:',
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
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
                      const Icon(
                        Icons.mail_outline_rounded,
                        size: 16,
                        color: DundaColors.onSurface,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          DundaStateController.supportEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodyMd(
                            color: DundaColors.onSurface,
                          ).copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Dunda Privacy Desk',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(fontSize: 12, height: 1.25),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTapDown: (_) => setState(() => _isWhatsAppDpoPressed = true),
              onTapUp: (_) => setState(() => _isWhatsAppDpoPressed = false),
              onTapCancel: () => setState(() => _isWhatsAppDpoPressed = false),
              onTap: () => showLegalInfoDialog(
                context,
                title: 'WhatsApp DPO Desk',
                message:
                    'Connecting to Dunda DPO Privacy Desk on WhatsApp or ${DundaStateController.supportEmail}...',
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _isWhatsAppDpoPressed
                      ? DundaColors.surfaceDim
                      : DundaColors.surface,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: DundaColors.surfaceDim.withValues(alpha: 0.85),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.chat_outlined,
                      size: 18,
                      color: DundaColors.onSurface,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'WhatsApp Help Desk',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTapDown: (_) => setState(() => _isDownloadCertPressed = true),
              onTapUp: (_) => setState(() => _isDownloadCertPressed = false),
              onTapCancel: () => setState(() => _isDownloadCertPressed = false),
              onTap: () => showLegalInfoDialog(
                context,
                title: 'ODPC Certificate (PDF)',
                message:
                    'Downloading Official ODPC Registration Certificate (Reg: ODPC ZM/2024/0981)...',
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _isDownloadCertPressed
                      ? DundaColors.surfaceDim
                      : DundaColors.surface,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: DundaColors.surfaceDim.withValues(alpha: 0.85),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.download_for_offline_outlined,
                      size: 18,
                      color: DundaColors.onSurface,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Download Registration Certificate (PDF)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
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

  Widget _buildStatutoryDataControlsSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DundaLegalSectionHeader(
            title: 'Manage Your Info',
            trailing: 'QUICK ACTIONS',
          ),
          GestureDetector(
            onTapDown: (_) => setState(() => _isExportJsonPressed = true),
            onTapUp: (_) => setState(() => _isExportJsonPressed = false),
            onTapCancel: () => setState(() => _isExportJsonPressed = false),
            onTap: () => showLegalInfoDialog(
              context,
              title: 'Download My Info',
              message: 'Getting a copy of your personal info ready...',
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: _isExportJsonPressed
                    ? DundaColors.surfaceDim
                    : DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: DundaColors.surfaceDim.withValues(alpha: 0.8),
                ),
                boxShadow: DundaElevation.cardLow,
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
                          color: DundaColors.onSurface,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Download My Info',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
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
          const SizedBox(height: 10),
          GestureDetector(
            onTapDown: (_) => setState(() => _isRequestPurgePressed = true),
            onTapUp: (_) => setState(() => _isRequestPurgePressed = false),
            onTapCancel: () => setState(() => _isRequestPurgePressed = false),
            onTap: () => showLegalInfoDialog(
              context,
              title: 'Delete My Account & Saved Songs',
              message:
                  'This will permanently delete your @chileshe_beats account and remove all saved offline songs.',
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: DundaColors.errorContainer.withValues(
                  alpha: _isRequestPurgePressed ? 0.35 : 0.25,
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
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Delete My Account & Saved Songs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.error,
                              fontWeight: FontWeight.w700,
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
}
