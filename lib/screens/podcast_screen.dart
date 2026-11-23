import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import 'podcast_player_screen.dart';
import 'podcast_show_screen.dart';

class _PodcastEpisode {
  final String id;
  final String showName;
  final String title;
  final String category;
  final String duration;
  final String quality;
  final String sizeLabel;
  final String publishedLabel;
  final String imageUrl;
  final double progress;
  final String remainingLabel;

  const _PodcastEpisode({
    required this.id,
    required this.showName,
    required this.title,
    required this.category,
    required this.duration,
    required this.quality,
    required this.sizeLabel,
    required this.publishedLabel,
    required this.imageUrl,
    this.progress = 0.0,
    this.remainingLabel = '',
  });
}

class _PodcastShow {
  final String id;
  final String title;
  final String host;
  final String category;
  final String listeners;
  final double rating;
  final String imageUrl;

  const _PodcastShow({
    required this.id,
    required this.title,
    required this.host,
    required this.category,
    required this.listeners,
    required this.rating,
    required this.imageUrl,
  });
}

class DundaPodcastScreen extends StatefulWidget {
  const DundaPodcastScreen({super.key});

  @override
  State<DundaPodcastScreen> createState() => _DundaPodcastScreenState();
}

class _DundaPodcastScreenState extends State<DundaPodcastScreen> {
  final PageController _heroPageController = PageController();
  int _heroPageIndex = 0;
  String _selectedCategory = 'All';
  bool _autoSyncEnabled = false;
  final Set<String> _savedEpisodeIds = <String>{};
  _PodcastEpisode? _activeEpisode;
  bool _isPlaying = false;
  double _miniProgress = 0.42;

  static const List<String> _categories = [
    'All',
    'Music & Culture',
    'Street & Comedy',
    'Tech & Hustle',
    'True Crime',
    'News & Politics',
  ];

  static const List<_PodcastShow> _topShows = [
    _PodcastShow(
      id: 'show_1',
      title: 'That Zed Podcast',
      host: 'Royce & K-Star',
      category: 'Music & Culture',
      listeners: '84K Listeners',
      rating: 4.9,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCi7W0vDU-E4-5YwtUQo0B1LAspW2uUksgGtsC8xToyNyGs6UxXdUeZ1y8mzyHDK6Ol3M1OrEKx9K_BbpbMyleqXGQGIvAxb4EG33QQKdYB3BvSQ3yKdlt3w6euX6LB0mGgtyiWCEdlSpDn3InPIwa6BChMRW5NRgASRL3B9jVR2UTvSIuwP1OE7il0288PdOvyNqpzJ6-WDad7C5QGoDmDRTbb0MsJD1QDw39Hcbc',
    ),
    _PodcastShow(
      id: 'show_2',
      title: 'Zed Talks Unfiltered',
      host: 'Society & Vibe',
      category: 'News & Politics',
      listeners: '52K Listeners',
      rating: 4.8,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBEK7Zr6EjvmWP9B8twwEKwCUv2V9LXJWU0x-pPhxAiec5hMTwmnFCzeho1Acye1VgI6-v-k0LPHU3CqAYIko75hyyRd8T-WZPbB1L6PO5tHyezKinX8ScxTjj6K2v0R3dKxfCNjkvk4M7WL1R7rR-bK-drOS0CDGxxyW9EuwZBQG-xQCDHuprcRp1MkqCWufBKYtHIklHLewgB5BF4lOPPHY9fUaMSQy12JmGrhfU',
    ),
    _PodcastShow(
      id: 'show_3',
      title: 'Sound & Studio',
      host: 'Mag44 Masterclass',
      category: 'Music & Culture',
      listeners: '41K Listeners',
      rating: 5.0,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA54dAH2T1jm9g9B3kENFxv80P3XF8B5UDEdT49kWPzhEcSLPOudIr-be7O0QENGx83m5p23uEfua6AiMxq0mtSn-aMAZUuwFcdXOHnjCt-LF-_CuTKj27Yaw3qj3cGCqDzQnY_vQ5lU7gI_5nVp3II8vfC709JV9i1TsGblnCE0L9eq2P6Dv_ErZLvThbFLUruBNGw9s18qMT8h-WePAEWD1d-pk8CIy0iz9eJJds',
    ),
    _PodcastShow(
      id: 'show_4',
      title: 'From the Komboni',
      host: 'Lore & Stories',
      category: 'True Crime',
      listeners: '38K Listeners',
      rating: 4.9,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAJ7_uyn9x4ZZgWPWe65IPDV_qsCDhhLjkr8bDbG-Myj66u9GwkHWF4jWDm1oBv5yDFHSuVuFLYfBsvW931mcNTSeKPTawiOVHEb3x6jn0Og0-drJIYK0O1JBbX8ZcIdyFSx63lgJR3vsBxpVgyBN2t0rg5dPXQUdjBix_bjGP7y0TxQTVKLr-0JebF66uiPWUTWJ-zkkqI_MPlVXg3CurO2q_OxxcjNovNoNjmOUw',
    ),
  ];

  static const List<_PodcastEpisode> _episodes = [
    _PodcastEpisode(
      id: 'ep_142',
      showName: 'That Zed Podcast',
      title: 'Yo Maps on Scaling Beats to Global Arenas & Studio Evolution',
      category: 'Music & Culture',
      duration: '1h 12m',
      quality: 'HQ',
      sizeLabel: '32MB',
      publishedLabel: 'EP 142 • Today',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAwSIkgiMt3k5-dDKloU5yQQ-5R3oTeFM1NnaPzplE917t3tx3y_OSWXcrVpNcm_dr0xND01uvfFrmq0JYyyLYq1UIfIV4pyLj1Evo2UHNuTwjGauGvo2yQKfeBwTpY9DHwj0iG5l3ZvMgc5bffvL9Zaak_YkeP4i83nsGCyaipE1XPw9Zes_8n0Za626D2uKAfnl51zDEw_2b6fRH-lmqDGx4LRJJVK6EDDdzGQDg',
      progress: 0.42,
      remainingLabel: '42m left',
    ),
    _PodcastEpisode(
      id: 'ep_141',
      showName: 'Ba Guy Guy Street Banter',
      title: 'Market Chronicles & Weekend Commute Stories',
      category: 'Street & Comedy',
      duration: '45 min',
      quality: 'Lite',
      sizeLabel: '16MB',
      publishedLabel: 'Yesterday',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCnBkXd3ePxobow75NHU-WRmHg4FwOtTpCOju2C71O6J9Yoer1bUY19bCqLTgBEt9DUvDW4NplG5IiNDf5rlKr8hUPWIQA4w6dOq7HwynEm66NC4hojat15FEsRMOgMXDDsSaclnUVFy0d1g459MfoI-LlbzE4oKKMluKVqFgwIB8tpEXzJ7Ne97nc-yDmsWWFAgzFd1T9iEIAxrqQH_nWbqck1B3YxZP5vZ2RspYI',
      progress: 0.65,
      remainingLabel: '16m left',
    ),
    _PodcastEpisode(
      id: 'ep_140',
      showName: 'Tech Hustle',
      title: 'FinTech, Mobile Money & Creator Monetization',
      category: 'Tech & Hustle',
      duration: '38 min',
      quality: 'Lite',
      sizeLabel: '14MB',
      publishedLabel: '2 days ago',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA4K-wAydDgiy13zvSRWx4YHKjWopLuxkJma9wg09NAEErv7RNiN_NES6qEUx9oFVCbITH0Td_Ql6dT9rZlcs4AHbkFRqt-7AMpmnBSDk5x3nwub7aZEJyQ3hrjUL4r5NwGQBNAm3jaJ36Rn_ffKBMVB6pH6y4ElbvzoV_JIGRPHFeGMeQKY6KtV3hrcdbXr-VBm4AlXTNafBzFvcD8shg9ZFDz_lYzwSeZD8OO3bM',
      progress: 0.30,
      remainingLabel: '26m left',
    ),
    _PodcastEpisode(
      id: 'ep_139',
      showName: 'Behind the Hit',
      title: 'How ‘Aweah’ Was Built: Yo Maps & Mr Stash',
      category: 'Music & Culture',
      duration: '48 min',
      quality: 'HQ',
      sizeLabel: '21MB',
      publishedLabel: '3 days ago',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDGv2ae9E4yug0R5OETqAJJsz4i-_FAEQLBvueAMamuDVJTiIULL_m7eR48_AKTD9SS8Aq0OLTvqrwOEbTqlqiNhj3Jsn7btSpqVhZNsQYEkX40MZXwwQhVIp14opxCKzbYzPhC55KY_2dMgZeBFEpSbbnCckdAA_7bG-z-lNpsKlZyFtnrb3MGL5Hh93WmK7SFW9vjwPPO_lusnulzQtH97rqt0cUQbYP5GLzrpVc',
    ),
    _PodcastEpisode(
      id: 'ep_138',
      showName: 'Culture Talk',
      title: 'Hip-Hop Roots: Slapdee & Macky 2',
      category: 'Music & Culture',
      duration: '1h 05m',
      quality: 'HQ',
      sizeLabel: '29MB',
      publishedLabel: '4 days ago',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCI8dQvrsme6vifonXxHZ_vHhgx6cRlCzoxSCt1ntytzmPqalYwmkx1s3axYYOaffDp_S5AuWFgyWRfNJBhFkqJkNl0gUEldwWIjo9d5sX_ZZ808C3x46T2mfzjYI9vyLlSWfS_ywLGUD9OnlVwI0VR-5lW3rfkgoWgLwdw9EH-gHEi6RGWiewBT5EDRMruPr9FAOxciPPle-1J5B9g4wMvCTX67iHZ89xXMVbeu1A',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _activeEpisode = _episodes.first;
  }

  @override
  void dispose() {
    _heroPageController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  List<_PodcastEpisode> get _filteredEpisodes {
    return _episodes.where((ep) {
      return _selectedCategory == 'All' || ep.category == _selectedCategory;
    }).toList();
  }

  List<_PodcastShow> get _filteredShows {
    return _topShows.where((show) {
      return _selectedCategory == 'All' || show.category == _selectedCategory;
    }).toList();
  }

  void _openPodcastSearchSheet({
    required List<_PodcastEpisode> episodes,
    required List<_PodcastShow> shows,
    required String hintText,
    required String emptyMessage,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => _PodcastSearchSheet(
        episodes: episodes,
        shows: shows,
        hintText: hintText,
        emptyMessage: emptyMessage,
        onSelectEpisode: (ep) {
          Navigator.of(sheetCtx).pop();
          _playEpisode(ep);
          _openEpisodePlayer(ep);
        },
        onSelectShow: (show) {
          Navigator.of(sheetCtx).pop();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DundaPodcastShowScreen(
                showTitle: show.title,
                hostName: show.host,
                category: show.category,
                listeners: show.listeners,
                rating: show.rating,
                imageUrl: show.imageUrl,
              ),
            ),
          );
        },
      ),
    );
  }

  void _playEpisode(_PodcastEpisode ep) {
    setState(() {
      if (_activeEpisode?.id == ep.id) {
        _isPlaying = !_isPlaying;
      } else {
        _activeEpisode = ep;
        _isPlaying = true;
        _miniProgress = ep.progress > 0 ? ep.progress : 0.15;
      }
    });
  }

  void _toggleSaved(_PodcastEpisode ep) {
    setState(() {
      if (_savedEpisodeIds.contains(ep.id)) {
        _savedEpisodeIds.remove(ep.id);
      } else {
        _savedEpisodeIds.add(ep.id);
      }
    });
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'All':
        return Icons.podcasts_rounded;
      case 'Music & Culture':
        return Icons.music_note_rounded;
      case 'Street & Comedy':
        return Icons.theater_comedy_rounded;
      case 'Tech & Hustle':
        return Icons.bolt_rounded;
      case 'True Crime':
        return Icons.search_rounded;
      case 'News & Politics':
        return Icons.newspaper_rounded;
      default:
        return Icons.podcasts_rounded;
    }
  }

  void _openCategoriesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Podcast Categories',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      tooltip: 'Cancel',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: _categories.map((cat) {
                      final isSelected = cat == _selectedCategory;
                      return ListTile(
                        leading: Icon(
                          _categoryIcon(cat),
                          color: isSelected
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                        ),
                        title: Text(
                          cat,
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        onTap: () {
                          setState(() => _selectedCategory = cat);
                          Navigator.of(sheetCtx).pop();
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DundaColors.surfaceContainerHighest,
                      foregroundColor: DundaColors.onSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Cancel',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;
    final filteredEpisodes = _filteredEpisodes;
    final filteredShows = _filteredShows;
    final bannerEpisodes = filteredEpisodes.isNotEmpty
        ? filteredEpisodes.take(4).toList()
        : _episodes.take(4).toList();
    final continueListening = _episodes.where((e) => e.progress > 0).toList();

    final p = DundaPalette.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(height: topPadding + 64),
              ),
              SliverToBoxAdapter(
                child: _buildHeroBannerCarousel(bannerEpisodes),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Container(
                    padding: const EdgeInsets.only(left: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: DundaColors.secondary,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Podcasts',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineLg(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Stories, banter, street culture & music breakdowns',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < _categories.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Builder(
                          builder: (context) {
                            final cat = _categories[i];
                            final isSelected = cat == _selectedCategory;
                            return PressableScaleButton(
                              pressedScale: 0.95,
                              onTap: () =>
                                  setState(() => _selectedCategory = cat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? DundaColors.primaryContainer
                                      : DundaColors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(9999),
                                  boxShadow: DundaElevation.cardLow,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _categoryIcon(cat),
                                      size: 15,
                                      color: isSelected
                                          ? DundaColors.onPrimaryContainer
                                          : DundaColors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat,
                                      style: DundaTypography.labelMd(
                                        color: isSelected
                                            ? DundaColors.onPrimaryContainer
                                            : DundaColors.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildTransitSyncBanner(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: _buildContinueListeningSection(continueListening),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: _buildTopShowsSection(filteredShows),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              if (filteredEpisodes.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      bottomPadding + (_activeEpisode != null ? 116 : 32),
                    ),
                    child: Center(
                      child: Text(
                        'No podcast episodes match your filter.',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
              else
                ..._buildPodcastCategoryRows(
                  filteredEpisodes,
                  bottomPadding,
                ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(topPadding),
          ),
          if (_activeEpisode != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomPadding + 14,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _buildMiniPlayer(_activeEpisode!),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopAppBar(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: DundaColors.surface.withValues(alpha: 0.88),
            boxShadow: DundaElevation.cardLow,
          ),
          padding: EdgeInsets.only(top: topPadding),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _goBack,
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: DundaColors.onSurface,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'DUNDA PODCASTS',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _openCategoriesSheet,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.category_rounded,
                        color: _selectedCategory == 'All'
                            ? DundaColors.onSurface
                            : DundaColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: () => _openPodcastSearchSheet(
                      episodes: _episodes
                          .where((e) => _savedEpisodeIds.contains(e.id))
                          .toList(),
                      shows: const [],
                      hintText: 'Search saved episodes…',
                      emptyMessage: 'No saved episodes yet',
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.add_rounded,
                        color: DundaColors.onSurface,
                        size: 22,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    key: const Key('podcast_search_icon'),
                    pressedScale: 0.92,
                    onTap: () => _openPodcastSearchSheet(
                      episodes: _episodes,
                      shows: _topShows,
                      hintText: 'Search podcasts, hosts, topics…',
                      emptyMessage: 'No podcasts or episodes found',
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.search_rounded,
                        color: DundaColors.onSurface,
                        size: 22,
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

  Widget _buildHeroBannerCarousel(List<_PodcastEpisode> bannerEpisodes) {
    if (bannerEpisodes.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 328,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _heroPageController,
            physics: const PageScrollPhysics(),
            itemCount: bannerEpisodes.length,
            onPageChanged: (index) {
              if (mounted) setState(() => _heroPageIndex = index);
            },
            itemBuilder: (context, index) {
              return _buildHeroBannerSlide(bannerEpisodes[index], index == 0);
            },
          ),
          if (bannerEpisodes.length > 1)
            Positioned(
              right: 20,
              bottom: 14,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(bannerEpisodes.length, (i) {
                  final active =
                      i == (_heroPageIndex % bannerEpisodes.length);
                  return GestureDetector(
                    onTap: () {
                      if (_heroPageController.hasClients) {
                        _heroPageController.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2.5,
                        vertical: 4,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant
                                  .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroBannerSlide(_PodcastEpisode ep, bool isPrimarySpotlight) {
    final isCurrent = _activeEpisode?.id == ep.id && _isPlaying;
    final isSaved = _savedEpisodeIds.contains(ep.id);

    return GestureDetector(
      onTap: () => _openEpisodePlayer(ep),
      child: SizedBox(
        height: 328,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                0.2126, 0.7152, 0.0722, 0, 0, //
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0, 0, 0, 0.65, 0,
              ]),
              child: DundaNetworkImage(
                url: ep.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    DundaColors.surface.withValues(alpha: 0.15),
                    DundaColors.surface.withValues(alpha: 0.85),
                    DundaColors.surface,
                  ],
                  stops: const [0.0, 0.70, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: DundaColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isPrimarySpotlight
                              ? '#1 TRENDING • ${ep.publishedLabel.toUpperCase()}'
                              : 'FEATURED • ${ep.publishedLabel.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ep.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.displayLgMobile(
                      color: DundaColors.onSurface,
                    ).copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${ep.showName} • ${ep.duration} • ${ep.category}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 18),
                  DundaHeroBannerActionRow(
                    primary: DundaBannerButton(
                      label: isCurrent ? 'Pause Episode' : 'Play Episode',
                      icon: isCurrent
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      isPrimary: true,
                      onTap: () => _playEpisode(ep),
                    ),
                    secondary: DundaBannerButton(
                      label: isSaved ? 'Saved' : 'Save (${ep.sizeLabel})',
                      icon: isSaved
                          ? Icons.offline_pin_rounded
                          : Icons.download_for_offline_outlined,
                      isActive: isSaved,
                      onTap: () => _toggleSaved(ep),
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

  Widget _buildTransitSyncBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DundaColors.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: DundaColors.onSecondaryContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Transit Cache',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Wi-Fi',
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 9.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Pre-download 3 short episodes for your commute',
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
          PressableScaleButton(
            pressedScale: 0.95,
            onTap: () => setState(() => _autoSyncEnabled = !_autoSyncEnabled),
            child: Container(
              height: 36,
              constraints: const BoxConstraints(minWidth: 108),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _autoSyncEnabled
                    ? DundaColors.primaryContainer
                    : DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: DundaElevation.cardLow,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 15,
                    color: _autoSyncEnabled
                        ? DundaColors.onPrimaryContainer
                        : DundaColors.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _autoSyncEnabled ? 'Synced' : 'Auto-Sync',
                    style: DundaTypography.labelMd(
                      color: _autoSyncEnabled
                          ? DundaColors.onPrimaryContainer
                          : DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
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

  Widget _buildContinueListeningSection(List<_PodcastEpisode> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: DundaColors.primary,
                      width: 4,
                    ),
                  ),
                ),
                child: Text(
                  'Continue Listening',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'QUEUE (${items.length})',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 1.0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final ep = items[index];
              final isCurrent = _activeEpisode?.id == ep.id && _isPlaying;
              return PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => _playEpisode(ep),
                child: Container(
                  width: 268,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: DundaNetworkImage(
                              url: ep.imageUrl,
                              width: 46,
                              height: 46,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ep.showName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  ep.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 13.5),
                                ),
                                Text(
                                  ep.remainingLabel,
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ).copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: DundaColors.primaryContainer,
                              shape: BoxShape.circle,
                              boxShadow: DundaElevation.cardLow,
                            ),
                            child: Icon(
                              isCurrent
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 20,
                              color: DundaColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9999),
                        child: LinearProgressIndicator(
                          value: ep.progress,
                          minHeight: 5,
                          backgroundColor: DundaColors.surfaceContainerHighest,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            DundaColors.primary,
                          ),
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

  Widget _buildTopShowsSection(List<_PodcastShow> shows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: DundaColors.secondary,
                  width: 4,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top Shows',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  'Curated creators driving the conversation',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 224,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            itemCount: shows.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final show = shows[index];
              return PressableScaleButton(
                pressedScale: 0.96,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DundaPodcastShowScreen(
                        showTitle: show.title,
                        hostName: show.host,
                        category: show.category,
                        listeners: show.listeners,
                        rating: show.rating,
                        imageUrl: show.imageUrl,
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  width: 148,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: DundaElevation.cardLow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            DundaNetworkImage(
                              url: show.imageUrl,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerLowest
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 12,
                                      color: DundaColors.primary,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      show.rating.toStringAsFixed(1),
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        show.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 13.5),
                      ),
                      Text(
                        show.host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ).copyWith(fontSize: 11.5),
                      ),
                      Text(
                        show.listeners,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurfaceVariant,
                        ).copyWith(fontSize: 10),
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

  List<Widget> _buildPodcastCategoryRows(
    List<_PodcastEpisode> filteredEpisodes,
    double bottomPadding,
  ) {
    final rows = <MapEntry<String, List<_PodcastEpisode>>>[];
    if (_selectedCategory == 'All') {
      rows.add(MapEntry('Trending', filteredEpisodes));
      for (final cat in _categories.where((c) => c != 'All')) {
        final items =
            filteredEpisodes.where((e) => e.category == cat).toList();
        if (items.isNotEmpty) {
          rows.add(MapEntry(cat, items));
        }
      }
    } else {
      rows.add(MapEntry(_selectedCategory, filteredEpisodes));
    }

    const accents = [
      DundaColors.secondary,
      DundaColors.primary,
      DundaColors.tertiary,
      DundaColors.primaryFixedDim,
    ];

    return [
      SliverPadding(
        padding: EdgeInsets.only(
          bottom: bottomPadding + (_activeEpisode != null ? 116 : 32),
        ),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final entry = rows[index];
              final accent = accents[index % accents.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.only(left: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: accent,
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: Text(
                                entry.key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ).copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          if (entry.key != 'Trending')
                            GestureDetector(
                              onTap: () => setState(
                                () => _selectedCategory = entry.key,
                              ),
                              child: Text(
                                'See All (${entry.value.length})',
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 196,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        itemCount: entry.value.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          return _buildCategoryEpisodeCard(entry.value[idx]);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
            childCount: rows.length,
          ),
        ),
      ),
    ];
  }

  Widget _buildCategoryEpisodeCard(_PodcastEpisode ep) {
    final isCurrent = _activeEpisode?.id == ep.id && _isPlaying;

    return PressableScaleButton(
      pressedScale: 0.97,
      onTap: () => _playEpisode(ep),
      child: Container(
        width: 192,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isCurrent
              ? DundaColors.surfaceContainerHigh
              : DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow:
              isCurrent ? DundaElevation.cardHigh : DundaElevation.cardLow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: 90,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DundaNetworkImage(
                      url: ep.imageUrl,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerLowest
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ep.duration,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 9),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerLowest
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ep.quality,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              ep.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 13),
            ),
            Text(
              ep.showName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontSize: 11),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ep.sizeLabel,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 9.5),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? DundaColors.primaryContainer
                        : DundaColors.surfaceContainerHigh,
                  ),
                  child: Icon(
                    isCurrent
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 16,
                    color: isCurrent
                        ? DundaColors.onPrimaryContainer
                        : DundaColors.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _switchEpisode(int delta) {
    final current = _activeEpisode;
    final idx =
        current == null ? 0 : _episodes.indexWhere((e) => e.id == current.id);
    final nextIdx =
        ((idx < 0 ? 0 : idx) + delta + _episodes.length) % _episodes.length;
    setState(() {
      _activeEpisode = _episodes[nextIdx];
      _isPlaying = true;
      _miniProgress = _episodes[nextIdx].progress;
    });
  }

  void _openEpisodePlayer(_PodcastEpisode ep) {
    Navigator.of(context).push(
      DundaPodcastPlayerScreen.buildRoute(
        showTitle: ep.showName,
        episodeTitle: ep.title,
        durationLabel: ep.duration,
        imageUrl: ep.imageUrl,
      ),
    );
  }

  Widget _buildMiniPlayer(_PodcastEpisode ep) {
    final isSaved = _savedEpisodeIds.contains(ep.id);

    return GestureDetector(
      key: const Key('podcast_mini_player'),
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -120) {
          _switchEpisode(1);
        } else if (velocity > 120) {
          _switchEpisode(-1);
        }
      },
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -180) {
          _openEpisodePlayer(ep);
        } else if (velocity > 220) {
          setState(() {
            _isPlaying = false;
            _activeEpisode = null;
          });
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHighest.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: DundaColors.surfaceDim.withValues(alpha: 0.75),
                width: 1,
              ),
              boxShadow: DundaElevation.cardHigh,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 6, 9),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _openEpisodePlayer(ep),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: DundaNetworkImage(
                            url: ep.imageUrl,
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openEpisodePlayer(ep),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                ep.showName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ep.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelSm(
                                  color: DundaColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(4, (i) {
                          final h =
                              _isPlaying ? (i.isEven ? 14.0 : 8.5) : 5.5;
                          return Container(
                            width: 2.5,
                            height: h,
                            margin:
                                const EdgeInsets.symmetric(horizontal: 1.5),
                            decoration: BoxDecoration(
                              color: _isPlaying
                                  ? DundaColors.secondary
                                  : DundaColors.onSurfaceVariant
                                      .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(width: 4),
                      PressableScaleButton(
                        pressedScale: 0.90,
                        onTap: () => setState(() => _isPlaying = !_isPlaying),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: DundaColors.onSurface,
                            size: 22,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.90,
                        onTap: () {
                          setState(() {
                            if (isSaved) {
                              _savedEpisodeIds.remove(ep.id);
                            } else {
                              _savedEpisodeIds.add(ep.id);
                            }
                          });
                          DundaStateController.instance.toggleSavePodcast(
                            ep.id,
                            customItem: DundaLibraryPodcastItem(
                              id: ep.id,
                              title: ep.title,
                              hostOrShow: ep.showName,
                              category: ep.category,
                              durationLabel: ep.duration,
                              imageUrl: ep.imageUrl,
                              isEpisode: true,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isSaved ? Icons.check_rounded : Icons.add_rounded,
                            color: isSaved
                                ? DundaColors.secondary
                                : DundaColors.onSurface,
                            size: 20,
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Close player',
                        child: PressableScaleButton(
                          pressedScale: 0.90,
                          onTap: () {
                            setState(() {
                              _isPlaying = false;
                              _activeEpisode = null;
                            });
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              color: DundaColors.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 2.5,
                  width: double.infinity,
                  color: DundaColors.surfaceDim.withValues(alpha: 0.8),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: _miniProgress.clamp(0.04, 1.0),
                    child: Container(
                      color: DundaColors.secondary,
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

class _PodcastSearchSheet extends StatefulWidget {
  final List<_PodcastEpisode> episodes;
  final List<_PodcastShow> shows;
  final ValueChanged<_PodcastEpisode> onSelectEpisode;
  final ValueChanged<_PodcastShow> onSelectShow;
  final String hintText;
  final String emptyMessage;

  const _PodcastSearchSheet({
    required this.episodes,
    required this.shows,
    required this.onSelectEpisode,
    required this.onSelectShow,
    required this.hintText,
    required this.emptyMessage,
  });

  @override
  State<_PodcastSearchSheet> createState() => _PodcastSearchSheetState();
}

class _PodcastSearchSheetState extends State<_PodcastSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  late List<_PodcastEpisode> _episodeResults;
  late List<_PodcastShow> _showResults;

  @override
  void initState() {
    super.initState();
    _episodeResults = widget.episodes;
    _showResults = widget.shows;
    _controller.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _controller.text.toLowerCase().trim();
    setState(() {
      _episodeResults = q.isEmpty
          ? widget.episodes
          : widget.episodes
              .where((e) =>
                  e.title.toLowerCase().contains(q) ||
                  e.showName.toLowerCase().contains(q) ||
                  e.category.toLowerCase().contains(q))
              .toList();
      _showResults = q.isEmpty
          ? widget.shows
          : widget.shows
              .where((s) =>
                  s.title.toLowerCase().contains(q) ||
                  s.host.toLowerCase().contains(q) ||
                  s.category.toLowerCase().contains(q))
              .toList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _showResults.length + _episodeResults.length;

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: DundaColors.outlineVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: DundaTypography.bodyMd(color: DundaColors.onSurface),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle:
                    DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: DundaColors.onSurfaceVariant,
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: DundaColors.onSurfaceVariant,
                          size: 18,
                        ),
                        onPressed: _controller.clear,
                      )
                    : null,
                filled: true,
                fillColor: DundaColors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '$totalCount result${totalCount == 1 ? '' : 's'}',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: totalCount == 0
                ? Center(
                    child: Text(
                      widget.emptyMessage,
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      if (_showResults.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'SHOWS',
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ).copyWith(letterSpacing: 1.2),
                          ),
                        ),
                        for (final s in _showResults) ...[
                          ListTile(
                            onTap: () => widget.onSelectShow(s),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: DundaColors.surfaceContainerLow,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: DundaNetworkImage(
                                url: s.imageUrl,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              s.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodyMd(
                                color: DundaColors.onSurface,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${s.host} • ${s.category}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                      if (_episodeResults.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 8),
                          child: Text(
                            'EPISODES',
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ).copyWith(letterSpacing: 1.2),
                          ),
                        ),
                        for (final ep in _episodeResults) ...[
                          ListTile(
                            onTap: () => widget.onSelectEpisode(ep),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: DundaColors.surfaceContainerLow,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: DundaNetworkImage(
                                url: ep.imageUrl,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              ep.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodyMd(
                                color: DundaColors.onSurface,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${ep.showName} • ${ep.duration}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.play_circle_outline_rounded,
                              color: DundaColors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
