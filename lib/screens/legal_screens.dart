import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/legal_document_widgets.dart';

/// Terms of Service screen using dark high-contrast headings & sub-headings.
class DundaTermsOfServiceScreen extends StatefulWidget {
  const DundaTermsOfServiceScreen({super.key});

  @override
  State<DundaTermsOfServiceScreen> createState() =>
      _DundaTermsOfServiceScreenState();
}

class _DundaTermsOfServiceScreenState extends State<DundaTermsOfServiceScreen> {
  final List<bool> _open = [true, false, false, false, false, false];

  void _toggle(int index) {
    setState(() => _open[index] = !_open[index]);
  }

  @override
  Widget build(BuildContext context) {
    return DundaLegalDocumentShell(
      headerTitle: 'Terms of Service',
      fallbackRoute: '/profile',
      trustLabel: 'Fair Rules • Built for Listeners & Artists',
      trustSublabel: 'DUNDA TERMS & CONDITIONS • v2025.03',
      children: [
        const DundaLegalMetaBanner(
          badgeText: 'USER AGREEMENT',
          badgeIcon: Icons.description_outlined,
          categoryLabel: 'Terms & Conditions',
          categoryIcon: Icons.gavel_rounded,
          title: 'Terms of Service & Usage Rules',
          subtitle:
              'Clear rules covering streaming, offline saves, passes, Mobile Money payments, and live radio participation.',
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: BouncingScrollPhysics(),
            child: Row(
              children: [
                DundaLegalMetaPill(
                  icon: Icons.calendar_month_outlined,
                  prefix: 'Updated: ',
                  value: '15 Mar 2025',
                ),
                SizedBox(width: 6),
                DundaLegalMetaPill(
                  icon: Icons.verified_outlined,
                  prefix: 'Version: ',
                  value: 'v2025.03',
                ),
                SizedBox(width: 6),
                DundaLegalMetaPill(
                  icon: Icons.public_rounded,
                  prefix: 'Scope: ',
                  value: 'Dunda Music & Radio',
                ),
              ],
            ),
          ),
        ),
        const DundaLegalSummaryCard(
          eyebrow: 'KEY HIGHLIGHTS',
          durationLabel: 'Quick Read',
          tiles: [
            DundaLegalSummaryTileData(
              icon: Icons.headphones_rounded,
              title: 'Personal Listening',
              description:
                  'Streams and downloads are licensed for private enjoyment on your personal phone or tablet.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.payments_outlined,
              title: 'Pass Transparency',
              description:
                  'Daily, weekly, and monthly passes expire automatically with zero surprise renewals unless enabled.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.offline_pin_outlined,
              title: 'Offline Vault Rules',
              description:
                  'Cached tracks remain playable while your account pass is active and encrypted to your device.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.forum_outlined,
              title: 'Respectful Community',
              description:
                  'Live FM shoutouts and comments must stay respectful and free from spam or harassment.',
            ),
          ],
        ),
        const DundaLegalSectionHeader(
          title: 'Service Terms Breakdown',
          trailing: '6 Clauses',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DundaLegalAccordionCard(
                number: '01',
                title: 'Eligibility & Account Security',
                subtitle: 'Account Registration & Phone Verification',
                isOpen: _open[0],
                onTap: () => _toggle(0),
                body: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DundaLegalBulletItem(
                      boldPrefix: 'Age & Consent:',
                      text:
                          ' You must be at least 13 years old (or have parent/guardian permission) to create a Dunda account.',
                    ),
                    SizedBox(height: 8),
                    DundaLegalBulletItem(
                      boldPrefix: 'Accurate Details:',
                      text:
                          ' Keep your mobile number accurate so OTP verification and Mobile Money receipts arrive securely.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '02',
                title: 'Personal Streaming & Fair Use',
                subtitle: 'Music, Podcasts & Live Radio Access',
                isOpen: _open[1],
                onTap: () => _toggle(1),
                body: Text(
                  'Your Dunda subscription grants a non-transferable license to stream tracks, podcasts, and live FM stations for non-commercial personal listening. Re-recording, scraping streams, or redistributing encrypted audio files is prohibited.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '03',
                title: 'Offline Vault & SD Card Storage',
                subtitle: 'Encrypted Commute Downloads',
                isOpen: _open[2],
                onTap: () => _toggle(2),
                body: Text(
                  'Tracks stored on your phone or SD card remain protected for offline playback within the Dunda app. Offline files refresh automatically when your device reconnects or when a pass renews.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '04',
                title: 'Billing, Passes & Refunds',
                subtitle: 'MTN MoMo, Airtel Money, Zamtel & Cards',
                isOpen: _open[3],
                onTap: () => _toggle(3),
                body: Text(
                  'All pass prices are shown upfront before payment confirmation. Duplicate or failed mobile money debits are reversed within 24–72 hours via our billing desk.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '05',
                title: 'Radio Shoutouts & Acceptable Use',
                subtitle: 'Studio Chat & Community Standards',
                isOpen: _open[4],
                onTap: () => _toggle(4),
                body: Text(
                  'Messages sent to live stations or artist hubs must not include hate speech, impersonation, scams, or unauthorized advertisements. Accounts violating community guidelines may be suspended.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '06',
                title: 'Updates & Dispute Resolution',
                subtitle: 'Changes & Legal Support Desk',
                isOpen: _open[5],
                onTap: () => _toggle(5),
                body: Text(
                  'When these Terms are updated, Dunda highlights changes in-app before they take effect. Any service disputes can be resolved directly through ${DundaStateController.supportEmail} or WhatsApp Support.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
            ],
          ),
        ),
        const DundaLegalSectionHeader(
          title: 'Legal Support',
          trailing: 'DIRECT DESK',
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.8),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.support_agent_rounded,
                size: 20,
                color: DundaColors.onSurface,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Questions about Dunda Terms?',
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${DundaStateController.supportEmail} • Response within 24h',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => showLegalInfoDialog(
                  context,
                  title: 'Dunda Legal Desk',
                  message:
                      'Contact our legal desk at ${DundaStateController.supportEmail} or WhatsApp Support to request a full PDF copy of v2025.03 Terms of Service.',
                ),
                child: Text(
                  'Contact',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Music Rights & Artist Pay transparency screen using dark headings & sub-headings.
class DundaMusicRightsScreen extends StatefulWidget {
  const DundaMusicRightsScreen({super.key});

  @override
  State<DundaMusicRightsScreen> createState() => _DundaMusicRightsScreenState();
}

class _DundaMusicRightsScreenState extends State<DundaMusicRightsScreen> {
  final List<bool> _open = [true, false, false, false, false];

  void _toggle(int index) {
    setState(() => _open[index] = !_open[index]);
  }

  @override
  Widget build(BuildContext context) {
    return DundaLegalDocumentShell(
      headerTitle: 'Music Rights & Artist Pay',
      fallbackRoute: '/profile',
      trustLabel: 'Transparent Royalties • Direct Creator Payouts',
      trustSublabel: 'DUNDA RIGHTS & LICENSING • ARTIST FIRST',
      children: [
        const DundaLegalMetaBanner(
          badgeText: 'CREATOR TRANSPARENCY',
          badgeIcon: Icons.copyright_rounded,
          categoryLabel: 'Licensing & Royalties',
          categoryIcon: Icons.music_note_rounded,
          title: 'Music Rights & Artist Payouts',
          subtitle:
              'How Dunda pays artists per stream, licenses live FM broadcasts, and handles copyright requests.',
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: BouncingScrollPhysics(),
            child: Row(
              children: [
                DundaLegalMetaPill(
                  icon: Icons.payments_outlined,
                  prefix: 'Split: ',
                  value: '70% Creator Pool',
                ),
                SizedBox(width: 6),
                DundaLegalMetaPill(
                  icon: Icons.account_balance_outlined,
                  prefix: 'CMO: ',
                  value: 'Licensed',
                ),
                SizedBox(width: 6),
                DundaLegalMetaPill(
                  icon: Icons.verified_user_outlined,
                  prefix: 'Payouts: ',
                  value: 'Monthly MoMo',
                ),
              ],
            ),
          ),
        ),
        const DundaLegalSummaryCard(
          eyebrow: 'ARTIST PAY SUMMARY',
          durationLabel: 'Payout Model',
          tiles: [
            DundaLegalSummaryTileData(
              icon: Icons.trending_up_rounded,
              title: '70% Royalty Pool',
              description:
                  'Net streaming revenue is allocated straight into artist and producer royalty payouts.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Direct Pass Revenue',
              description:
                  'Subscription passes & verified festival ticket purchases settle directly to rights holders.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.radio_rounded,
              title: 'Live FM Compliance',
              description:
                  'Every public radio station is broadcast with public-performance reporting enabled.',
            ),
            DundaLegalSummaryTileData(
              icon: Icons.shield_outlined,
              title: 'Copyright Protection',
              description:
                  'Fast takedown and ownership verification desk protecting independent masters.',
            ),
          ],
        ),
        const DundaLegalSectionHeader(
          title: 'Licensing & Payout Policies',
          trailing: '5 Topics',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DundaLegalAccordionCard(
                number: '01',
                title: 'Streaming Royalties & Split Accounting',
                subtitle: 'Per-Stream & Offline Vault Plays',
                isOpen: _open[0],
                onTap: () => _toggle(0),
                body: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DundaLegalBulletItem(
                      boldPrefix: 'Verified Plays:',
                      text:
                          ' Every 30+ second stream—including cached offline commute plays synced later—counts toward artist earnings.',
                    ),
                    SizedBox(height: 8),
                    DundaLegalBulletItem(
                      boldPrefix: 'Producer Credits:',
                      text:
                          ' Featured artists and beatmakers receive transparent split attribution in release metadata.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '02',
                title: 'Subscription & Event Pass Settlement',
                subtitle: 'Verified Creator & Promoter Wallets',
                isOpen: _open[1],
                onTap: () => _toggle(1),
                body: Text(
                  'Supporters unlock unlimited offline playback through daily, weekly, and monthly passes plus verified concert tickets via Mobile Money or card. Dunda settles creator earnings automatically with downloadable statements.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '03',
                title: 'Label & Collective Licensing',
                subtitle: 'Mechanical & Performance Rights',
                isOpen: _open[2],
                onTap: () => _toggle(2),
                body: Text(
                  'Catalog releases are cleared directly through independent distributors, record labels, and regional Collective Management Organisations (including ZAMCOPS) to ensure composers and lyricists are paid.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '04',
                title: 'Radio Broadcast & Podcast Rights',
                subtitle: 'Public FM Feeds & Creator Originals',
                isOpen: _open[3],
                onTap: () => _toggle(3),
                body: Text(
                  'Live FM streams carry station ownership credit cleanly in-app. Podcast hosts retain 100% ownership of their spoken-word episodes and transcripts.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
              const SizedBox(height: 10),
              DundaLegalAccordionCard(
                number: '05',
                title: 'Copyright Claims & Takedown Desk',
                subtitle: 'DMCA & Ownership Verification',
                isOpen: _open[4],
                onTap: () => _toggle(4),
                body: Text(
                  'If you own a master recording or composition and spot an uncredited upload, submit a verification notice to ${DundaStateController.supportEmail} for priority review within 24 hours.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 13, height: 1.625),
                ),
              ),
            ],
          ),
        ),
        const DundaLegalSectionHeader(
          title: 'Rights & Takedown Desk',
          trailing: 'CREATOR SUPPORT',
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.8),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                size: 20,
                color: DundaColors.onSurface,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Submit Rights Inquiry',
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${DundaStateController.supportEmail} • Creator Payout & DMCA Desk',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => showLegalInfoDialog(
                  context,
                  title: 'Music Rights & Takedown Desk',
                  message:
                      'Send release ISRC codes, distributor claims, or payout inquiries to ${DundaStateController.supportEmail} or WhatsApp Support.',
                ),
                child: Text(
                  'Open Desk',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
