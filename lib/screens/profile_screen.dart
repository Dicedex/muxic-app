import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import 'subscription_screen.dart';

/// Unified Profile & Settings screen combining current user info,
/// audio & playback controls, storage & downloads, notifications & language,
/// subscription entry card, and legal/support controls.
class DundaProfileScreen extends StatefulWidget {
  const DundaProfileScreen({super.key});

  @override
  State<DundaProfileScreen> createState() => _DundaProfileScreenState();
}

class _DundaProfileScreenState extends State<DundaProfileScreen> {
  final DundaStateController _appState = DundaStateController.instance;

  void _openEditAccountManagement() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DundaEditProfileScreen(),
      ),
    );
  }

  // Audio & Playback
  bool _minibusBassBoost = true;
  bool _liveFmVolumeMatch = true;
  double _crossfadeSeconds = 4.0;

  // Downloads & Storage
  String _preferredStorageDrive = 'sd'; // 'internal' | 'sd'
  bool _downloadWifiOnly = true;
  bool _smartOvernightCache = true;

  // Notifications & Language
  bool _djOnAirAlerts = true;
  bool _localReleaseRadar = true;
  bool _momoExpiryHeadsUp = true;
  String _selectedLanguage = 'English (Global)';

  static const String _avatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDnBD6U2uTso7WUb9yQj9yWAHYJ2UvsRwWECzwoxzkaLEHi4oohQn5zlr8KoXm8w-NgJOnAFJl_yS5uLR4LdDjhcjK6hEa-ml9J2fCvZXvK6a03Qm34U8gBkgLU1aLpOJ_waN8R_eMBgo-zEyKo5GIKJtHo5qQfX3KMwWjTLJf-oeTi2p0Nhp59PST8mjxKcPA-r0Thwk0MUYlCb0WwcmWI5P6__oNRwmNCYkxXpDE';

  static const List<String> _languages = [
    'English (Global)',
    'Cibemba',
    'Chinyanja',
    'Chitonga',
    'Silozi',
  ];

  @override
  void initState() {
    super.initState();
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

  void _openSubscriptionScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DundaSubscriptionScreen(),
      ),
    );
  }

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

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 74,
                bottom: bottomPadding + 156,
                left: 16,
                right: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. User Information Card
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 30),
                        child: _buildIdentityCard(),
                      ),
                      const SizedBox(height: 22),

                      // 2. Preferences & Account (Account Edit + Audio, Storage, Alerts & Language)
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 80),
                        child: _buildPreferencesHeader(),
                      ),
                      const SizedBox(height: 10),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 95),
                        child: _buildAccountManagementCard(),
                      ),
                      const SizedBox(height: 14),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 110),
                        child: _buildAudioPlaybackCard(),
                      ),
                      const SizedBox(height: 14),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 140),
                        child: _buildStorageDownloadsCard(),
                      ),
                      const SizedBox(height: 14),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 170),
                        child: _buildNotificationsAndLanguageCard(),
                      ),
                      const SizedBox(height: 22),

                      // 3. Subscription Card (below Preferences -> opens Subscription details & options)
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 200),
                        child: _buildSubscriptionCard(),
                      ),
                      const SizedBox(height: 22),

                      // 4. Rules, Legal Info & Support
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 230),
                        child: _buildLegalAndSupportSection(),
                      ),
                      const SizedBox(height: 22),

                      // 5. Log Out & App Info
                      _buildFooterSection(),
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
            child: _buildFixedTopHeader(topPadding),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: const DundaMiniPlayer(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            ),
          ),

          // Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTopHeader(double topPadding) {
    final p = DundaPalette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: p.glassSurface,
            border: Border(
              bottom: BorderSide(
                color: p.border.withValues(alpha: 0.7),
                width: 0.8,
              ),
            ),
            boxShadow: p.cardShadow,
          ),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 52),
                      child: Text(
                        'Profile & Settings',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: p.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PressableScaleButton(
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

  Widget _buildIdentityCard() {
    final p = DundaPalette.of(context);
    if (!_appState.isSignedIn) {
      return Container(
        key: const Key('profile_guest_card'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border.withValues(alpha: 0.7)),
          boxShadow: p.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: p.accent.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: p.accent,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guest Listener',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: p.onSurface,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Sign in or create an account to save your library, passes, and preferences.',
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
            Row(
              children: [
                Expanded(
                  child: PressableScaleButton(
                    key: const Key('profile_login_button'),
                    pressedScale: 0.96,
                    onTap: () => Navigator.of(context).pushNamed('/login'),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.primary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Log In',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: p.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PressableScaleButton(
                    key: const Key('profile_signup_button'),
                    pressedScale: 0.96,
                    onTap: () => Navigator.of(context).pushNamed('/signup'),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.cardElevated,
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(
                          color: p.border.withValues(alpha: 0.9),
                        ),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Sign Up',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: p.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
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
    return Container(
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
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: p.accent.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: const DundaNetworkImage(
                  url: _avatarUrl,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _appState.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: p.onSurface,
                            ).copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: p.accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _appState.userHandle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: p.accent,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_appState.userLocation} • Member since 2024',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: p.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PressableScaleButton(
                key: const Key('edit_profile_button'),
                pressedScale: 0.94,
                onTap: _openEditAccountManagement,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: DundaColors.surface,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: DundaColors.surfaceDim.withValues(alpha: 0.9),
                    ),
                  ),
                  child: Text(
                    'Edit',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: DundaColors.surfaceDim.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 12),
          _buildUserDetailLine(
            icon: Icons.email_outlined,
            label: _appState.userEmail,
          ),
          const SizedBox(height: 6),
          _buildUserDetailLine(
            icon: Icons.phone_outlined,
            label: _appState.userPhone,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: DundaColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildUserStat(
                    value: '${_appState.likedSongsVaultCount}',
                    label: 'Saved Songs',
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: DundaColors.surfaceDim,
                ),
                Expanded(
                  child: _buildUserStat(
                    value: '18',
                    label: 'Following',
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: DundaColors.surfaceDim,
                ),
                Expanded(
                  child: _buildUserStat(
                    value: '38h',
                    label: 'Listened',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetailLine({
    required IconData icon,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: DundaColors.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildUserStat({
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DundaTypography.titleSm(
            color: DundaColors.secondary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Preferences & Account',
        style: DundaTypography.headlineMd(
          color: DundaColors.onSurface,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildCardSectionHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: DundaColors.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.titleSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountManagementCard() {
    if (!_appState.isSignedIn) {
      return Container(
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.7),
          ),
          boxShadow: DundaElevation.cardLow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildActionRow(
              icon: Icons.login_rounded,
              title: 'Log In to Dunda',
              subtitle: 'Phone number, email, WhatsApp or Google',
              onTap: () => Navigator.of(context).pushNamed('/login'),
            ),
            _buildInsetDivider(),
            _buildActionRow(
              icon: Icons.person_add_alt_1_rounded,
              title: 'Create Free Account',
              subtitle: 'Sync your library, playlists & commuter passes',
              onTap: () => Navigator.of(context).pushNamed('/signup'),
            ),
          ],
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DundaColors.surfaceDim.withValues(alpha: 0.7),
        ),
        boxShadow: DundaElevation.cardLow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.manage_accounts_outlined,
            title: 'Edit Profile & Account',
            subtitle: '${_appState.userName} • ${_appState.userPhone}',
            onTap: _openEditAccountManagement,
          ),
          _buildInsetDivider(),
          _buildActionRow(
            icon: Icons.security_rounded,
            title: 'Password & Devices',
            subtitle: '1 active device • OTP verified',
            onTap: _openEditAccountManagement,
          ),
        ],
      ),
    );
  }

  Widget _buildAudioPlaybackCard() {
    final quality = _appState.cellularStreamingQuality;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardSectionHeader(
            icon: Icons.equalizer_rounded,
            title: 'Audio Quality & Playback',
          ),
          const SizedBox(height: 14),

          // Data Saver Mode Toggle
          _buildSwitchRow(
            title: 'Data Saver Mode',
            subtitle: 'Stream at 48kbps on mobile networks',
            value: _appState.isLiteMode,
            onChanged: (_) => _appState.toggleLiteMode(),
          ),
          _buildHairlineDivider(),

          // Cellular Quality Picker
          Text(
            'Audio Quality (Mobile Data)',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildQualityChip(
                  id: 'saver',
                  label: 'Data Saver',
                  sub: '48 kbps',
                  selected: quality == 'saver',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQualityChip(
                  id: 'balanced',
                  label: 'Balanced',
                  sub: '128 kbps',
                  selected: quality == 'balanced',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQualityChip(
                  id: 'studio',
                  label: 'Studio',
                  sub: 'FLAC Hi-Fi',
                  selected: quality == 'studio',
                ),
              ),
            ],
          ),
          _buildHairlineDivider(),

          // Bass Boost
          _buildSwitchRow(
            title: 'Bus & Speaker Bass Boost',
            subtitle: 'Boosts vocal & bass clarity in noisy spaces',
            value: _minibusBassBoost,
            onChanged: (v) => setState(() => _minibusBassBoost = v),
          ),
          _buildHairlineDivider(),

          // Volume Normalization
          _buildSwitchRow(
            title: 'Keep Volume Even',
            subtitle: 'Matches loudness across songs and live radio',
            value: _liveFmVolumeMatch,
            onChanged: (v) => setState(() => _liveFmVolumeMatch = v),
          ),
          _buildHairlineDivider(),

          // Crossfade Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Smooth Song Mixing',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_crossfadeSeconds.round()}s',
                style: DundaTypography.labelMd(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: DundaColors.secondary,
              inactiveTrackColor: DundaColors.surfaceDim,
              thumbColor: DundaColors.secondary,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              value: _crossfadeSeconds,
              min: 0,
              max: 12,
              divisions: 12,
              onChanged: (val) => setState(() => _crossfadeSeconds = val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityChip({
    required String id,
    required String label,
    required String sub,
    required bool selected,
  }) {
    return PressableScaleButton(
      pressedScale: 0.96,
      onTap: () => _appState.setCellularStreamingQuality(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? DundaColors.secondary : DundaColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.labelSm(
                color: selected ? DundaColors.primary : DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.labelSm(
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : DundaColors.onSurfaceVariant,
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageDownloadsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardSectionHeader(
            icon: Icons.sd_card_outlined,
            title: 'Storage & SD Stash',
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '2.4 GB used',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '14.6 GB free',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Expanded(
                    flex: 28,
                    child: Container(color: DundaColors.secondary),
                  ),
                  Expanded(
                    flex: 32,
                    child: Container(color: DundaColors.primaryContainer),
                  ),
                  Expanded(
                    flex: 40,
                    child: Container(color: DundaColors.surfaceDim),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildStorageDriveChip(
                  id: 'internal',
                  icon: Icons.phone_android_rounded,
                  title: 'Internal',
                  subtitle: '1.0 GB used',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStorageDriveChip(
                  id: 'sd',
                  icon: Icons.sd_storage_outlined,
                  title: 'SD Card',
                  subtitle: '1.4 GB used',
                ),
              ),
            ],
          ),
          _buildHairlineDivider(),

          _buildSwitchRow(
            title: 'Download on Wi-Fi Only',
            subtitle: 'Saves your mobile data allowance',
            value: _downloadWifiOnly,
            onChanged: (v) => setState(() => _downloadWifiOnly = v),
          ),
          _buildHairlineDivider(),

          _buildSwitchRow(
            title: 'Save New Hits Overnight',
            subtitle: 'Caches Top 10 & radio highlights on Wi-Fi',
            value: _smartOvernightCache,
            onChanged: (v) => setState(() => _smartOvernightCache = v),
          ),
          _buildHairlineDivider(),

          Row(
            children: [
              Expanded(
                child: PressableScaleButton(
                  pressedScale: 0.97,
                  onTap: () => _showSnack('Cleared 840 MB temporary cache'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Clear Cache (840 MB)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PressableScaleButton(
                  pressedScale: 0.97,
                  onTap: () => _showSnack('Downloads folder up to date'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.error.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Delete Downloads',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.error,
                        fontWeight: FontWeight.w700,
                      ),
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

  Widget _buildStorageDriveChip({
    required String id,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _preferredStorageDrive == id;
    return PressableScaleButton(
      pressedScale: 0.97,
      onTap: () => setState(() => _preferredStorageDrive = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? DundaColors.secondary : DundaColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? DundaColors.primary
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.labelMd(
                      color: isSelected
                          ? Colors.white
                          : DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.labelSm(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.80)
                          : DundaColors.onSurfaceVariant,
                    ).copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsAndLanguageCard() {
    final currentMode = _appState.themeMode;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: DundaColors.surfaceDim.withValues(alpha: 0.7),
        ),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardSectionHeader(
            icon: Icons.tune_rounded,
            title: 'Alerts & Language',
          ),
          const SizedBox(height: 12),

          Text(
            'App Appearance Theme',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildThemeOptionChip(
                  chipKey: const Key('theme_mode_system'),
                  label: 'System',
                  icon: Icons.brightness_auto_rounded,
                  selected: currentMode == ThemeMode.system,
                  onTap: () => _appState.setThemeMode(ThemeMode.system),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildThemeOptionChip(
                  chipKey: const Key('theme_mode_light'),
                  label: 'Light',
                  icon: Icons.light_mode_rounded,
                  selected: currentMode == ThemeMode.light,
                  onTap: () => _appState.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildThemeOptionChip(
                  chipKey: const Key('theme_mode_dark'),
                  label: 'Dark',
                  icon: Icons.dark_mode_rounded,
                  selected: currentMode == ThemeMode.dark,
                  onTap: () => _appState.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          _buildHairlineDivider(),

          _buildSwitchRow(
            title: 'Studio DJ "ON AIR" Alerts',
            subtitle: 'Notify when favorite radio hosts go live',
            value: _djOnAirAlerts,
            onChanged: (v) => setState(() => _djOnAirAlerts = v),
          ),
          _buildHairlineDivider(),

          _buildSwitchRow(
            title: 'New Song Alerts',
            subtitle: 'New drops from artists you follow',
            value: _localReleaseRadar,
            onChanged: (v) => setState(() => _localReleaseRadar = v),
          ),
          _buildHairlineDivider(),

          _buildSwitchRow(
            title: 'Plan Renewal Reminder',
            subtitle: 'Reminder before your subscription expires',
            value: _momoExpiryHeadsUp,
            onChanged: (v) => setState(() => _momoExpiryHeadsUp = v),
          ),
          _buildHairlineDivider(),

          Text(
            'Language & Radio Prompts',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final lang in _languages)
                PressableScaleButton(
                  pressedScale: 0.96,
                  onTap: () => setState(() => _selectedLanguage = lang),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedLanguage == lang
                          ? DundaColors.secondary
                          : DundaColors.surface,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      lang,
                      style: DundaTypography.labelSm(
                        color: _selectedLanguage == lang
                            ? DundaColors.primary
                            : DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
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

  Widget _buildThemeOptionChip({
    required Key chipKey,
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      key: chipKey,
      pressedScale: 0.96,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? DundaColors.secondary : DundaColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? DundaColors.secondary
                : DundaColors.surfaceDim,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? DundaColors.primary
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: selected ? Colors.white : DundaColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Subscription',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        PressableScaleButton(
          pressedScale: 0.985,
          onTap: _openSubscriptionScreen,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              boxShadow: _cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: DundaColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: DundaColors.onPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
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
                              'ACTIVE',
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondary,
                                fontWeight: FontWeight.w800,
                              ).copyWith(fontSize: 9.5),
                            ),
                          ),
                          Text(
                            '${_appState.activePassExpiry} left',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _appState.activePassName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 15.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'View plan details, billing & upgrade options',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: DundaColors.secondary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegalAndSupportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Rules & Legal Info',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _buildActionRow(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                subtitle: 'Updated March 2025 • Rules for using Dunda',
                onTap: () =>
                    Navigator.of(context).pushNamed('/terms-of-service'),
              ),
              _buildInsetDivider(),
              _buildActionRow(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy & Data Protection',
                subtitle: 'Data privacy & security controls',
                onTap: () =>
                    Navigator.of(context).pushNamed('/privacy-policy'),
              ),
              _buildInsetDivider(),
              _buildActionRow(
                icon: Icons.copyright_rounded,
                title: 'Music Rights & Artist Pay',
                subtitle: 'Royalties, licensing & creator payouts',
                onTap: () =>
                    Navigator.of(context).pushNamed('/music-rights'),
              ),
              _buildInsetDivider(),
              _buildActionRow(
                icon: Icons.music_note_rounded,
                title: 'Dunda Artist Portal',
                subtitle: 'Distribute releases, analytics & royalty payouts',
                onTap: () => Navigator.of(context).pushNamed('/artist-portal'),
              ),
              _buildInsetDivider(),
              _buildActionRow(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'WhatsApp Help Concierge',
                subtitle: 'Tap to connect with Dunda Support',
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () {
                  final p = DundaPalette.of(context);
                  showDialog<void>(
                    context: context,
                    builder: (dlgCtx) => AlertDialog(
                      backgroundColor: p.cardElevated,
                      title: Text(
                        'Dunda Support Concierge',
                        style: DundaTypography.titleSm(color: p.onSurface),
                      ),
                      content: Text(
                        'Email: ${DundaStateController.supportEmail}\n'
                        'Live Chat: 24/7 WhatsApp Support Concierge',
                        style: DundaTypography.bodyMd(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dlgCtx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterSection() {
    final signedIn = _appState.isSignedIn;
    return Column(
      children: [
        PressableScaleButton(
          key: const Key('profile_auth_footer_button'),
          pressedScale: 0.96,
          onTap: () {
            if (signedIn) {
              _appState.signOut();
              Navigator.of(context).pushNamed('/login');
            } else {
              Navigator.of(context).pushNamed('/login');
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: _cardShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  signedIn ? Icons.logout_rounded : Icons.login_rounded,
                  size: 18,
                  color: signedIn ? DundaColors.error : DundaColors.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  signedIn ? 'Log Out' : 'Log In / Sign Up',
                  style: DundaTypography.labelMd(
                    color: signedIn ? DundaColors.error : DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Dunda Music & Radio • v2.4.1',
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: DundaColors.secondary,
          activeTrackColor: DundaColors.primaryContainer,
        ),
      ],
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    IconData trailingIcon = Icons.chevron_right_rounded,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: DundaColors.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: DundaColors.secondary,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              trailingIcon,
              color: DundaColors.onSurfaceVariant,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHairlineDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        height: 1,
        color: DundaColors.surfaceDim.withValues(alpha: 0.9),
      ),
    );
  }

  Widget _buildInsetDivider() {
    return Divider(
      height: 1,
      indent: 62,
      endIndent: 14,
      color: DundaColors.surfaceDim.withValues(alpha: 0.9),
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return DundaBottomNavBar(
      activeTab: '',
      bottomPadding: bottomPadding,
    );
  }
}

/// Edit Profile & Account Management sub-screen integrated directly into Settings.
class DundaEditProfileScreen extends StatefulWidget {
  const DundaEditProfileScreen({super.key});

  @override
  State<DundaEditProfileScreen> createState() => _DundaEditProfileScreenState();
}

class _DundaEditProfileScreenState extends State<DundaEditProfileScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _handleCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: _appState.userName);
    _handleCtrl = TextEditingController(text: _appState.userHandle);
    _emailCtrl = TextEditingController(text: _appState.userEmail);
    _phoneCtrl = TextEditingController(text: _appState.userPhone);
    _locationCtrl = TextEditingController(text: _appState.userLocation);
    _bioCtrl = TextEditingController(text: _appState.userBio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _handleCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    _appState.updateUserProfile(
      name: _nameCtrl.text,
      handle: _handleCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      location: _locationCtrl.text,
      bio: _bioCtrl.text,
    );
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Profile & account details updated'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _openPasswordSheet() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: DundaColors.surfaceContainerHigh,
        title: Text(
          'Password & 2FA Status',
          style: DundaTypography.headlineMd(color: DundaColors.onSurface)
              .copyWith(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Your account (${_appState.userPhone}) uses SMS OTP & password sign-in. Active devices: 1 Android / Mobile.',
          style: DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Done',
              style: DundaTypography.labelMd(
                color: DundaColors.onSurface,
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
                bottom: bottomPadding + 32,
                left: 16,
                right: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: DundaElevation.cardLow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Profile Information',
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _field(
                              label: 'Full Name',
                              controller: _nameCtrl,
                              fieldKey: const Key('edit_profile_name_field'),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              label: 'Username Handle',
                              controller: _handleCtrl,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              label: 'Bio',
                              controller: _bioCtrl,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              label: 'City / Location',
                              controller: _locationCtrl,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: DundaElevation.cardLow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Account Contact & Security',
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _field(
                              label: 'Email Address',
                              controller: _emailCtrl,
                            ),
                            const SizedBox(height: 12),
                            _field(
                              label: 'Mobile Number',
                              controller: _phoneCtrl,
                            ),
                            const SizedBox(height: 12),
                            Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                onTap: _openPasswordSheet,
                                leading: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: DundaColors.secondary,
                                ),
                                title: Text(
                                  'Password & Active Devices',
                                  style: DundaTypography.bodyMd(
                                    color: DundaColors.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Manage login security & sessions',
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      PressableScaleButton(
                        key: const Key('save_profile_changes_button'),
                        pressedScale: 0.97,
                        onTap: _saveProfile,
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: DundaColors.secondary,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Save Profile Changes',
                            style: DundaTypography.titleSm(
                              color: DundaColors.onPrimary,
                              fontWeight: FontWeight.w800,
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
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: EdgeInsets.only(top: topPadding),
                  decoration: BoxDecoration(
                    color: DundaColors.surface.withValues(alpha: 0.92),
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: SizedBox(
                    height: 60,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          PressableScaleButton(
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
                          Expanded(
                            child: Text(
                              'Edit Profile & Account',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.headlineMd(
                                color: DundaColors.onSurface,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    Key? fieldKey,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: DundaTypography.labelMd(
            color: DundaColors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          key: fieldKey,
          controller: controller,
          style: DundaTypography.bodyMd(color: DundaColors.onSurface),
          decoration: InputDecoration(
            filled: true,
            fillColor: DundaColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: DundaColors.surfaceDim),
            ),
          ),
        ),
      ],
    );
  }
}
