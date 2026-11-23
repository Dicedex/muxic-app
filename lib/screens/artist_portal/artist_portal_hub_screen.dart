import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';
import '../../widgets/dunda_motion.dart';

/// Main Dunda Artist Portal workspace featuring 5 integrated studio tabs
/// (Dashboard, Releases, Analytics, Royalties, Tools) and dedicated navigation
/// into full sub-screens for Uploads, Payouts, Shows, Fan Inbox, Settings & Team.
class DundaArtistPortalScreen extends StatefulWidget {
  final int initialTabIndex;

  const DundaArtistPortalScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<DundaArtistPortalScreen> createState() =>
      _DundaArtistPortalScreenState();
}

class _DundaArtistPortalScreenState extends State<DundaArtistPortalScreen> {
  final ArtistPortalController _portal = ArtistPortalController.instance;
  late int _activeTab;
  String _releaseFilter = 'All';

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 4);
    _portal.addListener(_onChanged);
  }

  @override
  void dispose() {
    _portal.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  static String _formatCompactInt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPad + 72,
                bottom: bottomPad + 92,
                left: 16,
                right: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: _buildActiveTabBody(),
                ),
              ),
            ),
          ),

          // Fixed Glass Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPad),
          ),

          // Portal Bottom Navigation Bar (5 Tabs)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomTabs(bottomPad),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPad) {
    final p = DundaPalette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(top: topPad),
          decoration: BoxDecoration(
            color: p.glassSurface,
            border: Border(
              bottom: BorderSide(color: p.border.withValues(alpha: 0.7)),
            ),
            boxShadow: p.cardShadow,
          ),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        Navigator.of(context).pushReplacementNamed('/home');
                      }
                    },
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: p.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Artist Portal',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: p.onSurface,
                                ).copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (_portal.isVerified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: p.primary,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${_portal.artistName} • ${_portal.artistHandle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: p.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PressableScaleButton(
                    key: const Key('artist_portal_upload_cta'),
                    pressedScale: 0.94,
                    onTap: () => Navigator.of(context)
                        .pushNamed('/artist-portal/upload'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: p.primary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: p.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Upload',
                            style: DundaTypography.labelSm(
                              color: p.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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

  Widget _buildActiveTabBody() {
    switch (_activeTab) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildCatalogTab();
      case 2:
        return _buildAnalyticsTab();
      case 3:
        return _buildRoyaltiesTab();
      default:
        return _buildToolsTab();
    }
  }

  Widget _buildOverviewTab() {
    final p = DundaPalette.of(context);
    const periods = ['7D', '28D', '90D', 'All Time'];
    final chartBars = _portal.selectedPeriod == '7D'
        ? const [0.42, 0.56, 0.48, 0.72, 0.65, 0.88, 0.94]
        : _portal.selectedPeriod == '90D'
            ? const [0.55, 0.62, 0.70, 0.68, 0.82, 0.91, 0.98]
            : const [0.35, 0.52, 0.60, 0.58, 0.75, 0.84, 0.92];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live Listeners Hero Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF141824), Color(0xFF211C4A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: p.highShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: DundaColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_portal.liveListenersNow} LISTENERS STREAMING LIVE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.primaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${_formatCompactInt(_portal.totalStreams)} Total Streams',
                style: DundaTypography.headlineLg(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatCompactInt(_portal.monthlyListeners)} monthly listeners • K ${_portal.availableBalanceZmw.toStringAsFixed(0)} ready for payout',
                style: DundaTypography.bodySm(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final period in periods)
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () => _portal.setPeriod(period),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _portal.selectedPeriod == period
                              ? DundaColors.primaryContainer
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          period,
                          style: DundaTypography.labelSm(
                            color: _portal.selectedPeriod == period
                                ? DundaColors.onPrimaryContainer
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2x2 Metric Cards
        Row(
          children: [
            Expanded(
              child: _PortalKpiCard(
                label: 'Monthly Listeners',
                value: _formatCompactInt(_portal.monthlyListeners),
                delta: '+14.2%',
                icon: Icons.people_alt_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PortalKpiCard(
                label: 'Playlist Adds',
                value: _formatCompactInt(_portal.playlistAdds),
                delta: '+9.6%',
                icon: Icons.playlist_add_check_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PortalKpiCard(
                label: 'Available Royalties',
                value: 'K ${_portal.availableBalanceZmw.toStringAsFixed(0)}',
                delta: 'MoMo Ready',
                icon: Icons.account_balance_wallet_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PortalKpiCard(
                label: 'Active Releases',
                value: '${_portal.releases.length}',
                delta: 'Catalog',
                icon: Icons.album_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Stream Trend Bar Chart
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stream Velocity (${_portal.selectedPeriod})',
                style: DundaTypography.titleSm(color: p.onSurface),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 112,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < chartBars.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: chartBars[i],
                                  widthFactor: 1,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: i == chartBars.length - 1
                                          ? p.primary
                                          : p.accent.withValues(alpha: 0.72),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
                              style: DundaTypography.labelSm(
                                color: p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Action Sub-Screen Launchers
        Text(
          'Artist Workspaces',
          style: DundaTypography.titleSm(color: p.onSurface),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _QuickWorkspaceChip(
              icon: Icons.cloud_upload_rounded,
              label: 'Distribute Release',
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/upload'),
            ),
            _QuickWorkspaceChip(
              icon: Icons.payments_rounded,
              label: 'Withdraw Royalties',
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/payout'),
            ),
            _QuickWorkspaceChip(
              icon: Icons.confirmation_number_rounded,
              label: 'Shows & Tickets',
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/events'),
            ),
            _QuickWorkspaceChip(
              icon: Icons.forum_rounded,
              label: 'Fan Inbox',
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/fans'),
            ),
            _QuickWorkspaceChip(
              icon: Icons.groups_rounded,
              label: 'Label & Team',
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/team'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCatalogTab() {
    final p = DundaPalette.of(context);
    const filters = ['All', 'Live', 'Scheduled', 'In Review'];
    final list = _releaseFilter == 'All'
        ? _portal.releases
        : _portal.releases.where((r) => r.status == _releaseFilter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Releases & Distribution (${list.length})',
                style: DundaTypography.headlineMd(color: p.onSurface),
              ),
            ),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () =>
                  Navigator.of(context).pushNamed('/artist-portal/upload'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: p.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '+ New Release',
                  style: DundaTypography.labelSm(color: p.onPrimary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in filters) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _releaseFilter == f,
                    onSelected: (_) => setState(() => _releaseFilter = f),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final rel in list) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 54,
                        height: 54,
                        child: DundaNetworkImage(
                          url: rel.artworkUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rel.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(color: p.onSurface),
                          ),
                          Text(
                            '${rel.type} • ${rel.genre} • ${rel.releaseDateLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            'ISRC ${rel.isrcCode} • ${_formatCompactInt(rel.streams)} streams',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(color: p.accent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _StatusBadge(label: rel.status),
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () => _portal.toggleReleasePitch(rel.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: rel.pitchedToEditorial
                              ? DundaColors.primaryContainer
                              : p.cardElevated,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          rel.pitchedToEditorial
                              ? 'Editorial Pitched'
                              : 'Pitch to Editors',
                          style: DundaTypography.labelSm(
                            color: rel.pitchedToEditorial
                                ? DundaColors.onPrimaryContainer
                                : p.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    final p = DundaPalette.of(context);
    const topCities = [
      ('Lusaka, ZM', 0.48),
      ('Kitwe & Copperbelt, ZM', 0.24),
      ('Ndola, ZM', 0.12),
      ('Livingstone, ZM', 0.08),
      ('Johannesburg / Diaspora', 0.08),
    ];
    const sources = [
      ('Dunda Radio Airplay', 0.36),
      ('Home & Release Radar', 0.31),
      ('User Playlists & Library', 0.22),
      ('Voice & Search Discovery', 0.11),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Audience & Stream Analytics',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
        const SizedBox(height: 12),
        _ProgressBreakdownCard(
          title: 'Top Listening Cities',
          items: topCities,
          barColor: p.primary,
        ),
        const SizedBox(height: 12),
        _ProgressBreakdownCard(
          title: 'Where Listeners Discover You',
          items: sources,
          barColor: p.accent,
        ),
      ],
    );
  }

  Widget _buildRoyaltiesTab() {
    final p = DundaPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border.withValues(alpha: 0.7)),
            boxShadow: p.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AVAILABLE ROYALTY BALANCE',
                style: DundaTypography.labelSm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                'K ${_portal.availableBalanceZmw.toStringAsFixed(2)}',
                style: DundaTypography.headlineLg(color: p.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                'Pending clearance: K ${_portal.pendingBalanceZmw.toStringAsFixed(2)} • Lifetime: K ${_portal.lifetimeEarningsZmw.toStringAsFixed(2)}',
                style: DundaTypography.bodySm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              PressableScaleButton(
                key: const Key('portal_request_payout_btn'),
                pressedScale: 0.96,
                onTap: () =>
                    Navigator.of(context).pushNamed('/artist-portal/payout'),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: p.primary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Request MoMo / Bank Payout',
                    style: DundaTypography.labelMd(
                      color: p.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Payout History (${_portal.payouts.length})',
          style: DundaTypography.titleSm(color: p.onSurface),
        ),
        const SizedBox(height: 10),
        for (final pay in _portal.payouts)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.65)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  color: p.accent,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${pay.method} • ${pay.destination}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(color: p.onSurface),
                      ),
                      Text(
                        '${pay.reference} • ${pay.dateLabel}',
                        style: DundaTypography.bodySm(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'K ${pay.amountZmw.toStringAsFixed(0)}',
                      style: DundaTypography.titleSm(color: p.onSurface),
                    ),
                    _StatusBadge(label: pay.status),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildToolsTab() {
    final p = DundaPalette.of(context);
    final items = [
      (
        icon: Icons.cloud_upload_rounded,
        title: 'Distribute Single, EP or Album',
        subtitle: 'ISRC generation, audio masters & editorial pitching',
        route: '/artist-portal/upload',
      ),
      (
        icon: Icons.confirmation_number_outlined,
        title: 'Concerts, Tours & Tickets',
        subtitle: '${_portal.events.length} upcoming live shows',
        route: '/artist-portal/events',
      ),
      (
        icon: Icons.forum_outlined,
        title: 'Fan Club Messages & Shoutouts',
        subtitle: '${_portal.fanMessages.length} listener messages waiting',
        route: '/artist-portal/fans',
      ),
      (
        icon: Icons.groups_outlined,
        title: 'Managers, Producers & Label Team',
        subtitle: '${_portal.teamMembers.length} collaborators with access',
        route: '/artist-portal/team',
      ),
      (
        icon: Icons.manage_accounts_outlined,
        title: 'Artist Identity & Booking Settings',
        subtitle: 'Bio, verified status & booking contacts',
        route: '/artist-portal/settings',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Studio & Creator Tools',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
        const SizedBox(height: 12),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: p.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: p.border.withValues(alpha: 0.7)),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Icon(item.icon, color: p.accent),
                title: Text(
                  item.title,
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                subtitle: Text(
                  item.subtitle,
                  style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: p.onSurfaceVariant,
                ),
                onTap: () => Navigator.of(context).pushNamed(item.route),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomTabs(double bottomPad) {
    final p = DundaPalette.of(context);
    const tabs = [
      (icon: Icons.dashboard_rounded, label: 'Overview'),
      (icon: Icons.album_rounded, label: 'Catalog'),
      (icon: Icons.bar_chart_rounded, label: 'Analytics'),
      (icon: Icons.payments_rounded, label: 'Royalties'),
      (icon: Icons.grid_view_rounded, label: 'Studio'),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPad),
          decoration: BoxDecoration(
            color: p.glassSurface,
            border: Border(
              top: BorderSide(color: p.border.withValues(alpha: 0.8)),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              height: 62,
              child: Row(
                children: [
                  for (int i = 0; i < tabs.length; i++)
                    Expanded(
                      child: InkWell(
                        key: Key('portal_tab_${tabs[i].label.toLowerCase()}'),
                        onTap: () => setState(() => _activeTab = i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tabs[i].icon,
                              size: 20,
                              color: _activeTab == i
                                  ? (p.isDark ? p.primary : p.accent)
                                  : p.onSurfaceVariant,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tabs[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.labelSm(
                                color: _activeTab == i
                                    ? p.onSurface
                                    : p.onSurfaceVariant,
                                fontWeight: _activeTab == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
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
}

class _PortalKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final IconData icon;

  const _PortalKpiCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: p.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  delta,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelSm(color: p.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.headlineMd(color: p.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(color: p.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _QuickWorkspaceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickWorkspaceChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return PressableScaleButton(
      pressedScale: 0.96,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border.withValues(alpha: 0.7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: p.accent),
            const SizedBox(width: 6),
            Text(
              label,
              style: DundaTypography.labelMd(color: p.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;

  const _StatusBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final isLive = label == 'Live' || label == 'Paid';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isLive
            ? DundaColors.primaryContainer.withValues(alpha: 0.55)
            : DundaColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        label,
        style: DundaTypography.labelSm(
          color: isLive ? DundaColors.onPrimaryContainer : DundaColors.secondary,
        ),
      ),
    );
  }
}

class _ProgressBreakdownCard extends StatelessWidget {
  final String title;
  final List<(String, double)> items;
  final Color barColor;

  const _ProgressBreakdownCard({
    required this.title,
    required this.items,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: DundaTypography.titleSm(color: p.onSurface),
          ),
          const SizedBox(height: 12),
          for (final entry in items) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(entry.$2 * 100).round()}%',
                  style: DundaTypography.labelSm(color: p.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(9999),
              child: LinearProgressIndicator(
                value: entry.$2,
                minHeight: 7,
                backgroundColor: p.cardElevated,
                color: barColor,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
