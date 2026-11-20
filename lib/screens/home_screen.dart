import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import 'radio_station_screen.dart';

class DundaHomeScreen extends StatefulWidget {
  const DundaHomeScreen({super.key});

  @override
  State<DundaHomeScreen> createState() => _DundaHomeScreenState();
}

class _DundaHomeScreenState extends State<DundaHomeScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final RadioApiService _radioApi = const RadioApiService();
  List<RadioStationModel> _liveRadioStations = RadioApiService.cachedStations;
  Timer? _radioRotateTimer;
  int _radioRotateIndex = 0;

  late final PageController _heroPageController;
  Timer? _heroAutoScrollTimer;
  int _heroBannerIndex = 0;

  static const List<({
    String tabLabel,
    String badgeText,
    IconData badgeIcon,
    String title,
    String subtitle,
    List<String> items,
    String imageUrl,
    String route,
  })> _heroBanners = [
    (
      tabLabel: 'Top Releases',
      badgeText: 'TOP RELEASES',
      badgeIcon: Icons.local_fire_department_rounded,
      title: 'Try Again (Deluxe)',
      subtitle: 'Yo Maps • Album • 14 Tracks',
      items: ['#1 Aweah VIP', '#2 So Mone', '#3 Confirmation'],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBKhbWAT3V-SxEd5-GkbUPrmXaQWMC5PxnYUC7WW2RzWEWASdu-eubP0iqdtZVDuYwFUANgnxVsFH0LvXFKSbQpAo6lvOxuz94pjTvvn35CBe57NnGJRTXy8UYJ0_qJwq8JF8LHUv2urtRIaoIei_REc3mDUvQEoQ8dUT9890Z6IRWV_1OlXJt4PgATmOEPSPP0jmGn1Nm0XGvUUWgEtXYN8sJFMklh9fGjhVrAhnM',
      route: '/player',
    ),
    (
      tabLabel: 'Top 100 Songs',
      badgeText: 'TOP 100 SONGS',
      badgeIcon: Icons.leaderboard_rounded,
      title: 'Dunda Top 100 Chart',
      subtitle: 'Updated daily • Most streamed hits today',
      items: ['1. Yo Maps - Aweah', '2. Chile One - Kondwa', '3. Chef 187 - Never Fold'],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBV98G6IxOLeinrEFIy3ei97MdKD_K2cnJNNs42FgNRDQfaq3KCinc71KbniAruW0DkPVUAymb4w4enksJUdkuOE3VytX19SZSgwwIUTQcs6wzszENNP1Z5OJMAqwgHEBlUNuuVJd1x2R9Tv93KE8aQjHEwAqQwjSA3rXaSM6JBgP_PBD5OSKcv2BXGoVd71k6GlkLWd6hxgDXGl4WWT0-oA8HQ4pUER5tDV0AaJKQ',
      route: '/explore',
    ),
    (
      tabLabel: 'Announcements',
      badgeText: 'ANNOUNCEMENTS',
      badgeIcon: Icons.campaign_rounded,
      title: 'Live FM & Offline Vault',
      subtitle: 'Station updates, passes & new features',
      items: ['Live Studio Line Open', 'Zero-Data Vault Active', 'HD Stream Ready'],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBWsS-cK--mIk4lQWgG1kIcG7triR35gseRmVdyVUpiTS7DPQ9rXMxqFHj1M9ftRlG_hZRXTNi-OKashpPtIMVG2As5j-zm74iBFlVvQI77tVp12sA8UOUPws0p3zveixZOsh0awtldRW7h5Br7xGvOVVG8zdRSSMH9hZsIOL9XT_BC0nNIoP0lcsJQiRu8zkCVl0BQG5NcSbAeDHgzHEqJ2De6_eveIDR0AbOlRcw',
      route: '/radio',
    ),
    (
      tabLabel: 'Headlines',
      badgeText: 'HEADLINES',
      badgeIcon: Icons.newspaper_rounded,
      title: 'Music & Culture Pulse',
      subtitle: 'Breaking stories & creator spotlights',
      items: ['Afrobeats Global Surge', 'Producer Beat Battles', 'Tech Pulse Ep. 42'],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAGLbYaaX0YEKhQBhWZl3vcGIhN44qntyk79lZBqAg1_Q7lsEglkHH1x90PDwsWG9l2uPG8EsimNUYCB9Nvna1vYjEf68Q8IweWOJjc8hJyJQgpAFKWQVWcrHpeGru2RCztJkVsNRkMTbCgTZnI0Atrqllre6TYYzd-v7kcI53j3gIWS-xVuw-VaXSZfr4ubP1m-R7Wtd328q-UiFzN9imy-b6uJKSYmqTGzb4kdck',
      route: '/podcasts',
    ),
  ];

  void _jumpToHeroSlide(int index) {
    setState(() => _heroBannerIndex = index);
    if (_heroPageController.hasClients) {
      _heroPageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
    _startHeroAutoScroll();
  }

  @override
  void initState() {
    super.initState();
    _heroPageController = PageController();
    _appState.addListener(_onGlobalStateChanged);
    _radioAudio.addListener(_onGlobalStateChanged);
    _ensureRadioRotationTimer();
    _startHeroAutoScroll();
    _loadLiveRadioStations();
  }

  void _startHeroAutoScroll() {
    _heroAutoScrollTimer?.cancel();
    _heroAutoScrollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_heroPageController.hasClients) return;
      final next = (_heroBannerIndex + 1) % _heroBanners.length;
      _heroPageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _ensureRadioRotationTimer() {
    if (_radioRotateTimer != null || _liveRadioStations.length <= 1) return;
    _radioRotateTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted || _liveRadioStations.isEmpty) return;
      if (_radioAudio.state.currentStation != null) return;
      setState(() {
        _radioRotateIndex = (_radioRotateIndex + 1) % _liveRadioStations.length;
      });
    });
  }

  Future<void> _loadLiveRadioStations() async {
    await for (final stations in _radioApi.watchStations()) {
      if (!mounted) return;
      setState(() {
        _liveRadioStations = stations;
        if (_radioRotateIndex >= stations.length) {
          _radioRotateIndex = 0;
        }
      });
      _ensureRadioRotationTimer();
    }
  }

  @override
  void dispose() {
    _heroAutoScrollTimer?.cancel();
    _heroPageController.dispose();
    _radioRotateTimer?.cancel();
    _appState.removeListener(_onGlobalStateChanged);
    _radioAudio.removeListener(_onGlobalStateChanged);
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const List<_JumpBackItemData> _jumpBackItems = [
    _JumpBackItemData(
      title: 'Aweah',
      subtitle: 'Yo Maps',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      hasActiveIndicator: true,
    ),
    _JumpBackItemData(
      title: 'Fwedede',
      subtitle: 'Dizmo ft. Jae Cash',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
    ),
    _JumpBackItemData(
      title: 'Ba Yubu',
      subtitle: 'Chef 187',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCc8AKQlp_mKI4n-HewPQWU6xPwxrES0AKpf48DI_DnAhiJ1eJOAEztiSEwa8MKghGKnqc38YVsijvLycE2MIDektLm_7NPVkse-cRmlnnBRgREwPOYoYFHb4Grk2tEMgpCTtouGrqhxOGo6a8sP77F-l2SNs_Vaz3VTq_k-wzmu7sawfcF26WFxTMnAPin1nvRDi8nyqqWL8Fixtr9v0zq904t_lxuN__0qCfxLY0',
    ),
    _JumpBackItemData(
      title: 'Never Fold',
      subtitle: 'Slapdee',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
    ),
    _JumpBackItemData(
      title: 'Blessings',
      subtitle: 'Pompi',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDsRvbNS9s9i8hwny8FW7BBv8r3RgPb5lLVQpqILc2WbuHJZnH-mex6rwOWIpfq3g2srDkPbYMFrZt-fbDvMAiHQH8mi0wGm-V5a_gJHy36MKDWu7SCPPdQ5dF-aZfkgCVZIwvD6nxa91K9EYsFf8ME9shI5oPRG7ZrpWvWnmHVI1tYp0W1WbygCXlGLUcZLzdrWa1VnL5UvlySVbfOMoVn64Q_u7bLmUjgxoN2GJU',
    ),
    _JumpBackItemData(
      title: 'Amalango',
      subtitle: 'Towela Kaira',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyuYOavrAo2i6k2apxkCgceguCBNYdXfC8FODEmuZ9aBTun8uqua7OrYqxeUb99UPC9imYIstt2JGftP4WpONLFejw-79ThoK_buNY4mb4y8vhvDZZw0SXK-u32_jGKS7bTpqcZLWGiUI_b0liJT1AmKhGmGximygGjwtDvHUBpOZQ0_k8Y7KkLluxtJnZFWTNYc2fz9Gc3E17M2qXBTRCs-3gdeldeibCAI0QY_k',
    ),
  ];

  static const List<_MusicCategoryItem> _mustListenItems = [
    _MusicCategoryItem(
      title: 'Aweah',
      subtitle: 'Yo Maps • Essential Cut',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
    ),
    _MusicCategoryItem(
      title: 'Ba Yubu',
      subtitle: 'Chef 187 • Album Highlight',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCc8AKQlp_mKI4n-HewPQWU6xPwxrES0AKpf48DI_DnAhiJ1eJOAEztiSEwa8MKghGKnqc38YVsijvLycE2MIDektLm_7NPVkse-cRmlnnBRgREwPOYoYFHb4Grk2tEMgpCTtouGrqhxOGo6a8sP77F-l2SNs_Vaz3VTq_k-wzmu7sawfcF26WFxTMnAPin1nvRDi8nyqqWL8Fixtr9v0zq904t_lxuN__0qCfxLY0',
    ),
    _MusicCategoryItem(
      title: 'Blessings',
      subtitle: 'Pompi • Soulful Pick',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDsRvbNS9s9i8hwny8FW7BBv8r3RgPb5lLVQpqILc2WbuHJZnH-mex6rwOWIpfq3g2srDkPbYMFrZt-fbDvMAiHQH8mi0wGm-V5a_gJHy36MKDWu7SCPPdQ5dF-aZfkgCVZIwvD6nxa91K9EYsFf8ME9shI5oPRG7ZrpWvWnmHVI1tYp0W1WbygCXlGLUcZLzdrWa1VnL5UvlySVbfOMoVn64Q_u7bLmUjgxoN2GJU',
    ),
  ];

  static const List<_MusicCategoryItem> _newArrivalItems = [
    _MusicCategoryItem(
      title: 'Fwedede',
      subtitle: 'Dizmo ft. Jae Cash',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
    ),
    _MusicCategoryItem(
      title: 'Never Fold',
      subtitle: 'Slapdee • Single',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
    ),
    _MusicCategoryItem(
      title: 'Amalango',
      subtitle: 'Towela Kaira • New Drop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyuYOavrAo2i6k2apxkCgceguCBNYdXfC8FODEmuZ9aBTun8uqua7OrYqxeUb99UPC9imYIstt2JGftP4WpONLFejw-79ThoK_buNY4mb4y8vhvDZZw0SXK-u32_jGKS7bTpqcZLWGiUI_b0liJT1AmKhGmGximygGjwtDvHUBpOZQ0_k8Y7KkLluxtJnZFWTNYc2fz9Gc3E17M2qXBTRCs-3gdeldeibCAI0QY_k',
    ),
  ];

  static const List<_MusicCategoryItem> _trendingItems = [
    _MusicCategoryItem(
      title: '#1 Aweah',
      subtitle: 'Yo Maps • 142K plays',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
    ),
    _MusicCategoryItem(
      title: '#2 Never Fold',
      subtitle: 'Slapdee • 98K plays',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
    ),
    _MusicCategoryItem(
      title: '#3 Fwedede',
      subtitle: 'Dizmo ft. Jae Cash',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
    ),
  ];

  static const List<_MusicCategoryItem> _podcastItems = [
    _MusicCategoryItem(
      title: 'Tech Pulse',
      subtitle: '12 Episodes • Culture & Audio',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCwWGX6GkA6qLdcHiX-K8V8uDws21oLULEtHEtEIR-s2-HSjgN3MgGqte-p251WP1MiXchaajK33rHuQPOA9bhkcu0MBGLTU0BBUTi2aM383imaKSc3aMhJGMPXlorW5liJc-318MFopISAQKgioTMcMSPV7uRVvNHWocMTCHg1dVUmQB-uInkvxA6PWDgo8WLIptNu3VSIfFxqfNRYWKkJ7nFzF47KqSQCtA66j6m4ozRkzQqzyH0Bx2mBUiHURx_jUa5Og5A9JA',
    ),
    _MusicCategoryItem(
      title: 'Dark Tales',
      subtitle: '45 Episodes • Storytelling',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC7EPSw444O726-PYGKAVs3ABpjmmwori554e00MHxJ_9ac1kzDPCSYlu0T8C7kwfNuIzlUeQ5xHddjhWQwiXUo63duP-P-5EH21ys22ZnfqhG8IOQ5v37gu0D452zGV2st_zFXIbYOBtrfBxZMQ2OOMKuMK5yz7gDw5iYSLNehHcllJz0R67J9QtdpMLrXWsWOJLSJYSXtNmWlf2ogOsoU0cCuSOme-JsvG6d--QEXbcleb84Nh5jMcNPtecsfyOr89ANkn7hDbg',
    ),
    _MusicCategoryItem(
      title: 'The Mind Lab',
      subtitle: '24 Episodes • Music & Culture',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBk1GIoOC84P1ndkgftOdGRBct7xDr_7Sk2p6E6eKSfqjTato8T5HirCoY1QZcZ2fUwOcxR8AoOx8z1jPsy7XJr2qvFv1G5A-DFTwjcKeCkpZtR5tl-zsnnQAPTJI1KI819gO7a6ol7wy0LMv4snIXm7RbkQxVNKPPCSfukN3A7KKUn8v8nUbgi3jt9Yril8m12ZN_9CDR02bBJYkdTf_l1R_uzCUXF-9JKJmP6U0lMxiQpNYgbDB0LXej7kD25Tm988JVGDrd04Q',
    ),
  ];

  static const List<_MusicGenreCardData> _musicGenres = [
    _MusicGenreCardData(
      title: 'Afrobeats',
      subtitle: 'Grooves & percussion',
      icon: Icons.music_note_rounded,
      accent: DundaColors.primary,
    ),
    _MusicGenreCardData(
      title: 'Amapiano',
      subtitle: 'Log drums & basslines',
      icon: Icons.graphic_eq_rounded,
      accent: DundaColors.secondary,
    ),
    _MusicGenreCardData(
      title: 'Hip-Hop & Rap',
      subtitle: 'Bars & boom-bap',
      icon: Icons.mic_rounded,
      accent: DundaColors.primary,
    ),
    _MusicGenreCardData(
      title: 'Afrofusion',
      subtitle: 'Local rhythms & anthems',
      icon: Icons.album_rounded,
      accent: DundaColors.secondary,
    ),
    _MusicGenreCardData(
      title: 'R&B & Soul',
      subtitle: 'Smooth vocals & chords',
      icon: Icons.favorite_border_rounded,
      accent: DundaColors.primary,
    ),
    _MusicGenreCardData(
      title: 'Gospel',
      subtitle: 'Choirs & uplifting praise',
      icon: Icons.auto_awesome_rounded,
      accent: DundaColors.secondary,
    ),
  ];

  static const List<_CreatorSpotlightData> _creators = [
    _CreatorSpotlightData(
      name: 'Mr Stash',
      badgeText: 'Beats',
      badgeTextColor: DundaColors.secondary,
      hasGradientRing: true,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCQOdDB7ra_goL4j3kHOlhaG6cJsky7AvZ8xR5J9OQvQ1VX7nG9o4SGgkkg3YO9PNSIcZsOyPGJpuUO5lghQWluJNseNWeU7Reeo_pDkM6q12JUCKcU3b6MzMNWILCfMpc4ook5SeHVHQvNZzuk12aSKWaEv8HbsUNHFfFYGEx5dXtuF7r4KR1JJlmIGHW9zm_b2TVTCeGSKwAgOTqsSvpyKw_rc1GtSNSAK4jxohw',
    ),
    _CreatorSpotlightData(
      name: 'Mag44',
      badgeText: 'Sound Lab',
      badgeTextColor: DundaColors.secondary,
      hasGradientRing: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCCBaa7MV9lNRiggakWsqvL4kxFpXvWwP4cjw7_zWK8W3BMKiK8yPDbhs7hoCzG9GVI0HpKdyaCM_Pn4mutAgx6QSo3W2dGyKnZKySLHXucVM5-fGluXR6OlLB4h-dieIqj-pfvK-8zph4QQFcyXKMuIRVV0MiaHvC3McsWoaCN6s71BcF1JiuI7Hfup9P582KB1xPOrHBRCrrt0RfJxg2WLZ15l5e0kB5-WIuvCSY',
    ),
    _CreatorSpotlightData(
      name: 'Kid Xoldier',
      badgeText: 'Amapiano',
      badgeTextColor: DundaColors.onSurfaceVariant,
      hasGradientRing: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDpcM2Rr0IS2eBNYxBgOG5bV3nxR8FI26yozwPiW3Oh09PNL2HYU8kcp42fgDkQGJnH7rrDjzJGv_1aNcPRpcvx6FHi6ZDrKyPC6DVcyHgfMaDMq9FunXwjOVKwGf9ZBxqc7QpcRE8dGZZCsyycKYXFxLlptW97UmkwdAwO-XOeuZRQ200MKRMf4Ooc0ZxdFlksJYifviDO450ZY3k8jHZwiC4bw0vYj03EbkVMEuM',
    ),
    _CreatorSpotlightData(
      name: 'Cleo Ice Queen',
      badgeText: 'Queen',
      badgeTextColor: DundaColors.tertiary,
      hasGradientRing: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB9qxK0XV0EPLND5cpkaKkGydmi6tbmBYp4LEc1IvqVqO33XXPZibe80rB4cMl9f2VPTTpdtO3OV8CTGHZEA8BvDUoMwNUmPUjKoEy6j7f5hZlYipYjdvJ9-Lpta3o0bx-Wru6b64xP97FYMCkkvNY53zEJhk_IT8VRg1knCQKJfu-tte0Z9uFqI59TvLL_sh60I9PiuTAaDnh5_6Z9toKijzkM5rZ-h-5901KWVNM',
    ),
    _CreatorSpotlightData(
      name: 'Macky 2',
      badgeText: 'Legend',
      badgeTextColor: DundaColors.secondary,
      hasGradientRing: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB_jqAMpWj5NsbEFCTdBfxuVINpGJEe_oHqkTVn04SUVDtNm74l4EnIgjCyOzg1PVYz3XsVKz6Z8uDLbbeNYpzJoJwyv92-m7WY3hFe1n9N6bLApJfPGdl_2jbp3EPqouHuV7rErobanHdJ6GEUMYhBNY7QvTRup8LCjohc1mH_WVK2kNOeS55G2pUlojy3MK4Q-bIMSDPLX_1fDOx7LDdvx5oA59g2y3gXMN4bSh8',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Feed (pt-16 pb-[148px])
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 64,
                bottom: bottomPadding + 148,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dynamic Greeting & Hardware Action Header
                  _buildGreetingAndFmBannerSection(),
                  const SizedBox(
                      height: 24), // space-y-space-xl (1.5rem = 24px)

                  // Section 2: Featured Hero Carousel
                  _buildFeaturedHeroCarouselSection(context),
                  const SizedBox(height: 24),

                  // Section 3: Podcasts
                  _buildMusicShelfSection(
                    title: 'Podcasts',
                    subtitle: 'Conversations, stories & culture',
                    icon: Icons.podcasts_rounded,
                    items: _podcastItems,
                    onSeeAllTap: () =>
                        Navigator.of(context).pushNamed('/podcasts'),
                  ),
                  const SizedBox(height: 24),

                  // Section 4: Jump Back In (2x3 Compact Hardware Grid)
                  _buildJumpBackInSection(),
                  const SizedBox(height: 24),

                  // Section 5: Must Listen
                  _buildMusicShelfSection(
                    title: 'Must Listen',
                    subtitle: 'Heavy rotation & essential cuts',
                    icon: Icons.headphones_rounded,
                    items: _mustListenItems,
                  ),
                  const SizedBox(height: 24),

                  // Section 6: New Arrivals
                  _buildMusicShelfSection(
                    title: 'New Arrivals',
                    subtitle: 'Fresh drops this week',
                    icon: Icons.new_releases_rounded,
                    items: _newArrivalItems,
                  ),
                  const SizedBox(height: 24),

                  // Section 7: Trending
                  _buildMusicShelfSection(
                    title: 'Trending',
                    subtitle: 'Rising on the charts',
                    icon: Icons.trending_up_rounded,
                    items: _trendingItems,
                  ),
                  const SizedBox(height: 24),

                  // Section 8: Music Genres
                  _buildGenresSection(),
                  const SizedBox(height: 24),

                  // Section 8: Producer & Artist Spotlights
                  _buildProducersSpotlightsSection(),
                  const SizedBox(height: 24),

                  // Community Acoustic Pulse Card
                  _buildOfflineSyncPulseCard(),
                ],
              ),
            ),
          ),

          // Fixed Top Header (header)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedTopHeader(topPadding),
          ),

          // Floating Mini Player (aside bottom-[68px])
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: _buildFloatingMiniPlayer(),
          ),

          // Fixed Bottom Navigation Bar (nav bottom-0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavigationBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTopHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.80),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Center Title: Home
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        'Home',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Brand Logo + DUNDA
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 32, // h-8
                            width: 32,
                            child: Image.network(
                              _dundaLogoUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.graphic_eq_rounded,
                                color: DundaColors.secondary,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8), // gap-space-sm
                          Text(
                            'DUNDA',
                            style: DundaTypography.headlineMd(
                              color: DundaColors.secondary,
                            ).copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),

                      // Right Profile Icon Button
                      PressableScaleButton(
                        pressedScale: 0.94,
                        onTap: () {
                          Navigator.of(context).pushNamed('/profile');
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: DundaColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: DundaColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingAndFmBannerSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        top: 12, // pt-space-md (0.75rem = 12px)
      ),
      child: Column(
        children: [
          // Live FM Studio Portal Banner / Tuning Switch
          DundaShimmerSweep(
            borderRadius: BorderRadius.circular(12),
            shimmerColor: DundaColors.secondary,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12), // rounded-xl
                boxShadow: DundaElevation.cardHigh,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Ambient glow orb (-right-6 -bottom-6 w-24 h-24 bg-secondary-container/10 blur-xl)
                  Positioned(
                    right: -24,
                    bottom: -24,
                    child: IgnorePointer(
                      child: AmbientGlowOrb(
                        width: 96,
                        height: 96,
                        color: DundaColors.secondaryContainer
                            .withValues(alpha: 0.10),
                        blurSigma: 24,
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.all(8), // p-space-sm (0.5rem = 8px)
                    child: Builder(
                      builder: (context) {
                        final rotatedStation = _liveRadioStations.isNotEmpty
                            ? _liveRadioStations[
                                _radioRotateIndex % _liveRadioStations.length]
                            : null;
                        final activeStation =
                            _radioAudio.state.currentStation ?? rotatedStation;
                        final isPlaying =
                            _radioAudio.state.currentStation != null &&
                                _radioAudio.state.isPlaying;
                        final freqLabel = activeStation?.frequency ?? 'LIVE FM';
                        final titleLabel = activeStation != null
                            ? '${activeStation.name} • ${activeStation.subtitle}'
                            : 'Live Radio • Tap to tune in';

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left Radio Info (tap to play / open station detail)
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (activeStation == null) {
                                    Navigator.of(context).pushNamed('/radio');
                                    return;
                                  }
                                  final playlist = _liveRadioStations.isNotEmpty
                                      ? _liveRadioStations
                                      : [activeStation];
                                  _radioAudio.play(activeStation, playlist);
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DundaRadioStationScreen(
                                        stationId: activeStation.id,
                                        stationName: activeStation.name,
                                        frequency: activeStation.frequency,
                                        showTitle: activeStation.subtitle,
                                        imageUrl: activeStation.imageUrl,
                                        streamUrl: activeStation.streamUrl,
                                        playlist: playlist,
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    // Radio Icon Box (w-10 h-10 rounded-lg bg-surface-container-lowest)
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          _PulseWidget(
                                            child: Icon(
                                              isPlaying
                                                  ? Icons.graphic_eq_rounded
                                                  : Icons.radio_outlined,
                                              size: 24,
                                              color: DundaColors.secondary,
                                            ),
                                          ),
                                          const Positioned(
                                            top: 4,
                                            right: 4,
                                            child: PingDot(
                                              size: 8,
                                              color: DundaColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8), // gap-space-sm
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6, // px-1.5
                                                  vertical: 2, // py-0.5
                                                ),
                                                decoration: BoxDecoration(
                                                  color: DundaColors
                                                      .secondaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          9999),
                                                ),
                                                child: Text(
                                                  isPlaying
                                                      ? 'LIVE NOW'
                                                      : 'ON AIR',
                                                  style:
                                                      DundaTypography.labelSm(
                                                    color:
                                                        DundaColors.onSecondary,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.9,
                                                  ).copyWith(fontSize: 9),
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: 4), // gap-space-xs
                                              Flexible(
                                                child: Text(
                                                  freqLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      DundaTypography.labelMd(
                                                    color:
                                                        DundaColors.secondary,
                                                    fontWeight: FontWeight.w700,
                                                  ).copyWith(
                                                          letterSpacing: 0.6),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 1),
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                                milliseconds: 350),
                                            layoutBuilder: (currentChild,
                                                previousChildren) {
                                              return Stack(
                                                alignment: Alignment.centerLeft,
                                                children: [
                                                  ...previousChildren,
                                                  if (currentChild != null)
                                                    currentChild,
                                                ],
                                              );
                                            },
                                            child: Text(
                                              titleLabel,
                                              key: ValueKey<String>(
                                                activeStation?.id ?? 'default',
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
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
                            ),
                            const SizedBox(width: 8),

                            // Right TUNE IN button
                            PressableScaleButton(
                              pressedScale: 0.95,
                              onTap: () {
                                Navigator.of(context).pushNamed('/radio');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14, // px-3.5
                                  vertical: 8, // py-2
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.secondary,
                                  borderRadius: BorderRadius.circular(9999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFB692)
                                          .withValues(alpha: 0.30),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'TUNE IN',
                                      style: DundaTypography.labelMd(
                                        color: DundaColors.onSecondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 4), // gap-1
                                    const Icon(
                                      Icons.sensors_rounded,
                                      size: 16,
                                      color: DundaColors.onSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedHeroCarouselSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Single Full-Width Sliding Banner with Multi-Item Row Preview
        SizedBox(
          height: 268,
          child: PageView.builder(
            controller: _heroPageController,
            physics: const PageScrollPhysics(),
            itemCount: _heroBanners.length,
            onPageChanged: (index) {
              setState(() => _heroBannerIndex = index);
            },
            itemBuilder: (context, index) {
              final banner = _heroBanners[index];
              return Padding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: 8,
                ),
                child: PressableScaleButton(
                  pressedScale: 0.985,
                  onTap: () => Navigator.of(context).pushNamed(banner.route),
                  child: Container(
                    decoration: BoxDecoration(
                      color: DundaColors.onSurface,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          banner.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: DundaColors.onSurface,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.90),
                                Colors.black.withValues(alpha: 0.50),
                                Colors.black.withValues(alpha: 0.20),
                              ],
                              stops: const [0.0, 0.62, 1.0],
                            ),
                          ),
                        ),
                        // Top Badge
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.primary,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  banner.badgeIcon,
                                  size: 12,
                                  color: DundaColors.onPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  banner.badgeText,
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bottom Content: Headline, Subtitle & Multi-Item Row
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          banner.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.headlineLg(
                                            color: Colors.white,
                                          ).copyWith(
                                              fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          banner.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.bodySm(
                                            color: Colors.white
                                                .withValues(alpha: 0.84),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: const BoxDecoration(
                                      color: DundaColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: DundaColors.onPrimary,
                                      size: 22,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Multi-item row inside the slide for fast readability
                              Row(
                                children: [
                                  for (int j = 0;
                                      j < banner.items.length;
                                      j++) ...[
                                    if (j > 0) const SizedBox(width: 6),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          banner.items[j],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.labelSm(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ).copyWith(fontSize: 10),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        // Tappable Slide Indicators (visitors can tap dots to jump directly)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < _heroBanners.length; i++)
              GestureDetector(
                onTap: () => _jumpToHeroSlide(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _heroBannerIndex == i ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: _heroBannerIndex == i
                          ? DundaColors.onSurface
                          : DundaColors.onSurfaceVariant
                              .withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildJumpBackInSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 20,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'Jump Back In',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'RECENT (6)',
                    style: DundaTypography.labelSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // gap-space-sm

          // 2x3 Grid (grid-cols-2 gap-space-sm = 8px)
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[0])),
                  const SizedBox(width: 8),
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[1])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[2])),
                  const SizedBox(width: 8),
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[3])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[4])),
                  const SizedBox(width: 8),
                  Expanded(child: _JumpBackGridCard(item: _jumpBackItems[5])),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMusicShelfSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<_MusicCategoryItem> items,
    VoidCallback? onSeeAllTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: DundaColors.secondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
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
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onSeeAllTap ??
                    () => Navigator.of(context).pushNamed('/explore'),
                child: Text(
                  'SEE ALL',
                  style: DundaTypography.labelSm(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return PressableScaleButton(
                pressedScale: 0.96,
                onTap: onSeeAllTap ??
                    () => Navigator.of(context).pushNamed('/player'),
                child: SizedBox(
                  width: 138,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 138,
                        height: 138,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: DundaColors.surfaceContainer,
                          boxShadow: DundaElevation.cardLow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: DundaNetworkImage(
                          url: item.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGenresSection() {
    const List<({
      String tag,
      List<Color> gradient,
      String imageUrl,
    })> visuals = [
      (
        tag: 'GROOVE',
        gradient: [Color(0xFF065F46), Color(0xFF047857), Color(0xFF064E3B)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      ),
      (
        tag: 'LOG DRUM',
        gradient: [Color(0xFF4C1D95), Color(0xFF6D28D9), Color(0xFF3B0764)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBV98G6IxOLeinrEFIy3ei97MdKD_K2cnJNNs42FgNRDQfaq3KCinc71KbniAruW0DkPVUAymb4w4enksJUdkuOE3VytX19SZSgwwIUTQcs6wzszENNP1Z5OJMAqwgHEBlUNuuVJd1x2R9Tv93KE8aQjHEwAqQwjSA3rXaSM6JBgP_PBD5OSKcv2BXGoVd71k6GlkLWd6hxgDXGl4WWT0-oA8HQ4pUER5tDV0AaJKQ',
      ),
      (
        tag: 'BARS',
        gradient: [Color(0xFF991B1B), Color(0xFFB91C1C), Color(0xFF7F1D1D)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
      ),
      (
        tag: 'ANTHEMS',
        gradient: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFF78350F)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBKhbWAT3V-SxEd5-GkbUPrmXaQWMC5PxnYUC7WW2RzWEWASdu-eubP0iqdtZVDuYwFUANgnxVsFH0LvXFKSbQpAo6lvOxuz94pjTvvn35CBe57NnGJRTXy8UYJ0_qJwq8JF8LHUv2urtRIaoIei_REc3mDUvQEoQ8dUT9890Z6IRWV_1OlXJt4PgATmOEPSPP0jmGn1Nm0XGvUUWgEtXYN8sJFMklh9fGjhVrAhnM',
      ),
      (
        tag: 'SOUL',
        gradient: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF172554)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAyuYOavrAo2i6k2apxkCgceguCBNYdXfC8FODEmuZ9aBTun8uqua7OrYqxeUb99UPC9imYIstt2JGftP4WpONLFejw-79ThoK_buNY4mb4y8vhvDZZw0SXK-u32_jGKS7bTpqcZLWGiUI_b0liJT1AmKhGmGximygGjwtDvHUBpOZQ0_k8Y7KkLluxtJnZFWTNYc2fz9Gc3E17M2qXBTRCs-3gdeldeibCAI0QY_k',
      ),
      (
        tag: 'PRAISE',
        gradient: [Color(0xFF0F766E), Color(0xFF0D9488), Color(0xFF134E4A)],
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: DundaColors.onSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.library_music_rounded,
                        size: 16,
                        color: DundaColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Genres & Sounds',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () => Navigator.of(context).pushNamed('/explore'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'EXPLORE',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns = constraints.maxWidth >= 600 ? 3 : 2;
              const double spacing = 10;
              final double itemWidth =
                  (constraints.maxWidth - (columns - 1) * spacing) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (int i = 0; i < _musicGenres.length; i++)
                    PressableScaleButton(
                      pressedScale: 0.96,
                      onTap: () => Navigator.of(context).pushNamed('/explore'),
                      child: Container(
                        width: itemWidth,
                        height: 98,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: visuals[i % visuals.length].gradient,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: visuals[i % visuals.length]
                                  .gradient
                                  .first
                                  .withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            // Subtle decorative glow circle
                            Positioned(
                              top: -18,
                              right: -18,
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            // Tilted corner artwork thumbnail
                            Positioned(
                              right: -8,
                              bottom: -8,
                              child: Transform.rotate(
                                angle: 0.18,
                                child: Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.network(
                                    visuals[i % visuals.length].imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color:
                                          Colors.black.withValues(alpha: 0.25),
                                      child: Icon(
                                        _musicGenres[i].icon,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Content: Tag pill + Genre title + Subtitle
                            Padding(
                              padding: const EdgeInsets.all(11),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: DundaColors
                                              .surfaceContainerLowest
                                              .withValues(alpha: 0.90),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              _musicGenres[i].icon,
                                              size: 11,
                                              color: DundaColors.onSurface,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              visuals[i % visuals.length].tag,
                                              style: DundaTypography.labelSm(
                                                color: DundaColors.onSurface,
                                                fontWeight: FontWeight.w700,
                                              ).copyWith(fontSize: 9),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 40),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _musicGenres[i].title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.titleSm(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ).copyWith(fontSize: 14, height: 1.2),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _musicGenres[i].subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.bodySm(
                                            color: Colors.white
                                                .withValues(alpha: 0.80),
                                          ).copyWith(
                                              fontSize: 10.5, height: 1.2),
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
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProducersSpotlightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.equalizer_rounded,
                      size: 20,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'Producers & Beatmakers',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'SEE ALL',
                  style: DundaTypography.labelSm(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8), // gap-space-sm
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(
            left: 16, // px-gutter
            right: 16,
            bottom: 4, // pb-space-xs
          ),
          child: Row(
            children: [
              for (int i = 0; i < _creators.length; i++) ...[
                if (i > 0) const SizedBox(width: 12), // gap-space-md
                _buildCreatorAvatarItem(_creators[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreatorAvatarItem(_CreatorSpotlightData creator) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed('/artist');
      },
      child: SizedBox(
        width: 80, // w-20
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circular Avatar with Ring + Verified Badge
            SizedBox(
              width: 64, // w-16
              height: 64, // h-16
              child: Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(2), // p-0.5
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: creator.hasGradientRing
                          ? null
                          : DundaColors.surfaceContainerHighest,
                      gradient: creator.hasGradientRing
                          ? const LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [
                                DundaColors.primary,
                                DundaColors.secondary,
                              ],
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: DundaNetworkImage(
                        url: creator.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          color: DundaColors.surfaceContainerLowest,
                          child: const Icon(
                            Icons.person,
                            color: DundaColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 20, // w-5
                      height: 20, // h-5
                      decoration: const BoxDecoration(
                        color: DundaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: DundaColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6), // gap-1.5
            Text(
              creator.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w600,
              ).copyWith(
                fontSize: 12,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6), // gap-1.5
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                creator.badgeText.toUpperCase(),
                style: DundaTypography.labelSm(
                  color: creator.badgeTextColor,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineSyncPulseCard() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        bottom: 16, // pb-space-lg
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12), // p-space-md (0.75rem = 12px)
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 3,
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
                  Container(
                    width: 36, // w-9
                    height: 36, // h-9
                    decoration: const BoxDecoration(
                      color: DundaColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.podcasts_rounded,
                      size: 20,
                      color: DundaColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 8), // gap-space-sm
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ready Offline',
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '6 tracks ready for minibus commute',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () {
                Navigator.of(context).pushReplacementNamed('/library');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-3
                  vertical: 4, // py-1
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'MANAGE',
                  style: DundaTypography.labelSm(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingMiniPlayer() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        bottom: 4, // pb-space-xs
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512), // max-w-lg
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12), // rounded-xl
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color:
                      DundaColors.surfaceContainerHigh.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.60),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Top 2px Progress Bar
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 2,
                      child: Container(
                        color: DundaColors.surfaceContainerHighest,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: _appState.playbackProgress, // w-2/5
                          child: Container(
                            decoration: BoxDecoration(
                              color: DundaColors.primaryContainer,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00E676)
                                      .withValues(alpha: 0.80),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Player Content (p-space-xs = 4px)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left Album + Track Info
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                Navigator.of(context).pushNamed('/player');
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: 4), // pl-space-xs
                                child: Row(
                                  children: [
                                    // Album Icon Box (w-11 h-11 rounded-lg bg-surface-container-lowest)
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.white
                                                .withValues(alpha: 0.15),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.album_outlined,
                                        size: 24,
                                        color: DundaColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8), // gap-space-sm
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  _appState.currentTrack
                                                      .shortMiniPlayerTitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      DundaTypography.labelMd(
                                                    color:
                                                        DundaColors.onSurface,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: 4), // gap-space-xs
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6, // px-1.5
                                                  vertical: 2, // py-0.5
                                                ),
                                                decoration: BoxDecoration(
                                                  color: DundaColors
                                                      .primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  'HQ',
                                                  style:
                                                      DundaTypography.labelSm(
                                                    color: DundaColors.secondary,
                                                    fontWeight: FontWeight.w700,
                                                  ).copyWith(fontSize: 9),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            _appState.currentTrack
                                                .genreStationSubtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DundaTypography.bodySm(
                                              color:
                                                  DundaColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Right Controls (pr-space-xs = 4px)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _HoverIconButton(
                                  icon: _appState.isCurrentTrackLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 22,
                                  defaultColor: _appState.isCurrentTrackLiked
                                      ? DundaColors.secondary
                                      : DundaColors.onSurfaceVariant,
                                  hoverColor: DundaColors.secondary,
                                  onTap: () {
                                    _appState.toggleLikeCurrentTrack();
                                  },
                                ),
                                const SizedBox(width: 4), // gap-space-xs
                                PressableScaleButton(
                                  pressedScale: 0.95,
                                  onTap: () {
                                    _appState.togglePlayPause();
                                  },
                                  child: Container(
                                    width: 44, // w-11
                                    height: 44, // h-11
                                    decoration: BoxDecoration(
                                      color: DundaColors.primaryContainer,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF00E676)
                                              .withValues(alpha: 0.35),
                                          blurRadius: 16,
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      _appState.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      size: 26,
                                      color: DundaColors.onPrimaryContainer,
                                    ),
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(double bottomPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.90),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.50),
                blurRadius: 12,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4), // px-space-xs
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const _BottomNavTab(
                    icon: Icons.radio_outlined,
                    label: 'Home',
                    isActive: true,
                  ),
                  _BottomNavTab(
                    icon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/explore');
                    },
                  ),
                  _BottomNavTab(
                    icon: Icons.waves_rounded,
                    label: 'Library',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/library');
                    },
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

class _JumpBackItemData {
  final String title;
  final String subtitle;
  final String imageUrl;
  final bool hasActiveIndicator;

  const _JumpBackItemData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.hasActiveIndicator = false,
  });
}

class _JumpBackGridCard extends StatefulWidget {
  final _JumpBackItemData item;

  const _JumpBackGridCard({required this.item});

  @override
  State<_JumpBackGridCard> createState() => _JumpBackGridCardState();
}

class _JumpBackGridCardState extends State<_JumpBackGridCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () {
          DundaStateController.instance.selectTrackByTitle(widget.item.title);
          Navigator.of(context).pushNamed('/player');
        },
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(6), // p-1.5
            decoration: BoxDecoration(
              color: _isHovered
                  ? DundaColors.surfaceContainerHigh
                  : DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            child: Row(
              children: [
                // 48x48 Artwork Thumbnail
                Container(
                  width: 48, // w-12
                  height: 48, // h-12
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(4), // rounded
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DundaNetworkImage(
                        url: widget.item.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: const Icon(
                          Icons.music_note_rounded,
                          color: DundaColors.primary,
                          size: 20,
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _isHovered ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 150),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.40),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 18,
                            color: DundaColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6), // gap-space-xs
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ).copyWith(
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.item.hasActiveIndicator)
                  Padding(
                    padding: const EdgeInsets.only(right: 4), // pr-1
                    child: Container(
                      width: 8, // w-2
                      height: 8, // h-2
                      decoration: const BoxDecoration(
                        color: DundaColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatorSpotlightData {
  final String name;
  final String badgeText;
  final Color badgeTextColor;
  final bool hasGradientRing;
  final String imageUrl;

  const _CreatorSpotlightData({
    required this.name,
    required this.badgeText,
    required this.badgeTextColor,
    required this.hasGradientRing,
    required this.imageUrl,
  });
}

class _HoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color defaultColor;
  final Color hoverColor;
  final VoidCallback onTap;

  const _HoverIconButton({
    required this.icon,
    required this.size,
    required this.defaultColor,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44, // w-11
          height: 44, // h-11
          child: Center(
            child: Icon(
              widget.icon,
              size: widget.size,
              color: _isHovered ? widget.hoverColor : widget.defaultColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavTab extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _BottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    this.onTap,
  });

  @override
  State<_BottomNavTab> createState() => _BottomNavTabState();
}

class _BottomNavTabState extends State<_BottomNavTab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isActive
        ? DundaColors.secondary
        : (_isHovered ? DundaColors.onSurface : DundaColors.onSurfaceVariant);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: widget.isActive
                      ? DundaColors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Icon(
                  widget.icon,
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(height: 2), // mt-0.5
              Text(
                widget.label,
                style: DundaTypography.labelSm(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tailwind `animate-pulse` effect for the radio icon.
class _MusicCategoryItem {
  final String title;
  final String subtitle;
  final String imageUrl;

  const _MusicCategoryItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

class _MusicGenreCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  const _MusicGenreCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });
}

class _PulseWidget extends StatefulWidget {
  final Widget child;

  const _PulseWidget({required this.child});

  @override
  State<_PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<_PulseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
      lowerBound: 0.5,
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
