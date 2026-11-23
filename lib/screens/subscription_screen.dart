import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/payment_checkout_sheet.dart';

class _SubscriptionPlanOption {
  final String id;
  final String name;
  final String priceLabel;
  final String periodLabel;
  final String expiryLabel;
  final String description;
  final String? badge;

  const _SubscriptionPlanOption({
    required this.id,
    required this.name,
    required this.priceLabel,
    required this.periodLabel,
    required this.expiryLabel,
    required this.description,
    this.badge,
  });
}

/// Dedicated Subscription Details & Plan Options screen opened from Profile.
class DundaSubscriptionScreen extends StatefulWidget {
  const DundaSubscriptionScreen({super.key});

  @override
  State<DundaSubscriptionScreen> createState() =>
      _DundaSubscriptionScreenState();
}

class _DundaSubscriptionScreenState extends State<DundaSubscriptionScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  bool _autoRenewEnabled = true;
  String _selectedPaymentMethod = 'MTN MoMo •••• 8890';
  late String _selectedPlanName;

  static const List<_SubscriptionPlanOption> _planOptions = [
    _SubscriptionPlanOption(
      id: 'pass_24h',
      name: '24-Hour Party Pass',
      priceLabel: 'K5',
      periodLabel: '24 hours',
      expiryLabel: '24 Hours',
      description: 'Unlimited ad-free listening & offline caching for a full day.',
    ),
    _SubscriptionPlanOption(
      id: 'commuter_7d',
      name: '7-Day Unlimited Commuter',
      priceLabel: 'K25',
      periodLabel: 'per week',
      expiryLabel: '7 Days, 0 Hours',
      description: 'Zero-data offline vault, Hi-Fi audio & live FM priority.',
      badge: 'POPULAR',
    ),
    _SubscriptionPlanOption(
      id: 'plus_30d',
      name: '30-Day Dunda Plus',
      priceLabel: 'K85',
      periodLabel: 'per month',
      expiryLabel: '30 Days, 0 Hours',
      description: 'Full catalog, lossless Hi-Fi, offline downloads & multi-device sync.',
      badge: 'BEST VALUE',
    ),
    _SubscriptionPlanOption(
      id: 'family_30d',
      name: 'Family & Crew Plan',
      priceLabel: 'K145',
      periodLabel: 'per month',
      expiryLabel: '30 Days, 0 Hours',
      description: 'Up to 5 listener accounts with separate libraries & recommendations.',
    ),
  ];

  static const List<String> _paymentMethods = [
    'MTN MoMo •••• 8890',
    'Airtel Money •••• 4412',
    'Visa Debit •••• 9021',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlanName = _appState.activePassName;
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _applySelectedPlan() {
    final chosen = _planOptions.firstWhere(
      (p) => p.name == _selectedPlanName,
      orElse: () => _planOptions[1],
    );
    showDundaPaymentCheckout(
      context,
      itemTitle: chosen.name,
      itemSubtitle: chosen.periodLabel,
      priceLabel: chosen.priceLabel,
      initialMethod: _selectedPaymentMethod,
      onConfirmed: () {
        _appState.activateOrExtendPass(
          passName: chosen.name,
          expiryLabel: chosen.expiryLabel,
          remainingFraction: 1.0,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 74,
                bottom: bottomPadding + 116,
                left: 16,
                right: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCurrentPlanHero(),
                      const SizedBox(height: 22),
                      _buildBenefitsCard(),
                      const SizedBox(height: 22),
                      _buildPlansSection(),
                      const SizedBox(height: 22),
                      _buildPaymentAndBillingCard(),
                      const SizedBox(height: 18),
                      _buildApplyPlanButton(),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => _showSnack(
                            'Your plan will remain active until ${_appState.activePassExpiry} ends',
                          ),
                          child: Text(
                            'Cancel Subscription',
                            style: DundaTypography.labelMd(
                              color: DundaColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Sticky Top Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPadding),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 10,
            child: const DundaMiniPlayer(
              padding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.94),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(
                        'Subscription',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PressableScaleButton(
                      pressedScale: 0.92,
                      onTap: () => Navigator.of(context).pop(),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: DundaColors.onSurface,
                          size: 24,
                        ),
                      ),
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

  Widget _buildCurrentPlanHero() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF14532D),
            Color(0xFF0A2E1A),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: DundaColors.secondary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: DundaColors.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'ACTIVE PLAN',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ).copyWith(letterSpacing: 0.8),
                ),
              ),
              const Icon(
                Icons.workspace_premium_rounded,
                color: DundaColors.primary,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _appState.activePassName,
            style: DundaTypography.headlineLg(
              color: Colors.white,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Remaining: ${_appState.activePassExpiry} • $_selectedPaymentMethod',
            style: DundaTypography.bodySm(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: _appState.activePassRemainingFraction,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.20),
              valueColor: const AlwaysStoppedAnimation<Color>(
                DundaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsCard() {
    const benefits = [
      (Icons.download_done_rounded, 'Offline Downloads & Zero-Data Vault'),
      (Icons.high_quality_rounded, 'Hi-Fi Lossless Audio Streaming'),
      (Icons.block_rounded, '100% Ad-Free Music & Live Radio'),
      (Icons.all_inclusive_rounded, 'Unlimited Skips & Custom Queues'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Included With Your Subscription',
            style: DundaTypography.titleSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < benefits.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  benefits[i].$1,
                  size: 18,
                  color: DundaColors.secondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    benefits[i].$2,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlansSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Available Plans & Options',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < _planOptions.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildPlanCard(_planOptions[i]),
        ],
      ],
    );
  }

  Widget _buildPlanCard(_SubscriptionPlanOption plan) {
    final isSelected = _selectedPlanName == plan.name;
    final isCurrent = _appState.activePassName == plan.name;

    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => setState(() => _selectedPlanName = plan.name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? DundaColors.secondary
                : DundaColors.surfaceDim,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: _cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? DundaColors.secondary : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? DundaColors.secondary
                      : DundaColors.onSurfaceVariant,
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: DundaColors.primary,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        plan.name,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            'CURRENT',
                            style: DundaTypography.labelSm(
                              color: DundaColors.secondary,
                              fontWeight: FontWeight.w800,
                            ).copyWith(fontSize: 9.5),
                          ),
                        )
                      else if (plan.badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.secondary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            plan.badge!,
                            style: DundaTypography.labelSm(
                              color: DundaColors.secondary,
                              fontWeight: FontWeight.w800,
                            ).copyWith(fontSize: 9.5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.description,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  plan.priceLabel,
                  style: DundaTypography.headlineMd(
                    color: DundaColors.secondary,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  plan.periodLabel,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentAndBillingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment & Billing',
            style: DundaTypography.titleSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final method in _paymentMethods)
                PressableScaleButton(
                  pressedScale: 0.96,
                  onTap: () => setState(() => _selectedPaymentMethod = method),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedPaymentMethod == method
                          ? DundaColors.secondary
                          : DundaColors.surfaceDim,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      method,
                      style: DundaTypography.labelSm(
                        color: _selectedPaymentMethod == method
                            ? DundaColors.primary
                            : DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Auto-Renew Plan',
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Automatically renew before expiration',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _autoRenewEnabled,
                onChanged: (v) => setState(() => _autoRenewEnabled = v),
                activeThumbColor: DundaColors.secondary,
                activeTrackColor: DundaColors.primaryContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApplyPlanButton() {
    final isSameAsActive = _selectedPlanName == _appState.activePassName;
    final label = isSameAsActive ? 'Renew Current Plan' : 'Switch to Selected Plan';

    return PressableScaleButton(
      pressedScale: 0.97,
      onTap: _applySelectedPlan,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: DundaColors.secondary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: DundaColors.secondary.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: DundaTypography.titleSm(
            color: DundaColors.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
