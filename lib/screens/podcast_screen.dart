import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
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
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';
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
      showName: 'Culture Radio',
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
    _searchController.dispose();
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
    final q = _searchQuery.trim().toLowerCase();
    return _episodes.where((ep) {
      final matchesCat =
          _selectedCategory == 'All' || ep.category == _selectedCategory;
      final matchesSearch = q.isEmpty ||
          ep.title.toLowerCase().contains(q) ||
          ep.showName.toLowerCase().contains(q) ||
          ep.category.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  List<_PodcastShow> get _filteredShows {
    final q = _searchQuery.trim().toLowerCase();
    return _topShows.where((show) {
      final matchesCat =
          _selectedCategory == 'All' || show.category == _selectedCategory;
      final matchesSearch = q.isEmpty ||
          show.title.toLowerCase().contains(q) ||
          show.host.toLowerCase().contains(q) ||
          show.category.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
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
    final heroEpisode =
        filteredEpisodes.isNotEmpty ? filteredEpisodes.first : _episodes.first;
    final continueListening = _episodes.where((e) => e.progress > 0).toList();

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(height: topPadding + 72),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Podcasts',
                        style: DundaTypography.headlineLg(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stories, banter, street culture & music breakdowns',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: DundaElevation.cardLow,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search podcasts, hosts, topics…',
                        hintStyle: DundaTypography.bodyMd(
                          color: DundaColors.onSurfaceVariant,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: DundaColors.onSurfaceVariant,
                          size: 20,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: DundaColors.onSurfaceVariant,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : const Icon(
                                Icons.mic_none_rounded,
                                color: DundaColors.onSurfaceVariant,
                                size: 20,
                              ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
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
                  child: _buildHeroSpotlightCard(heroEpisode),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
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
            height: 60,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _openCategoriesSheet,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.category_rounded,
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

  Widget _buildHeroSpotlightCard(_PodcastEpisode ep) {
    final isCurrent = _activeEpisode?.id == ep.id && _isPlaying;
    final isSaved = _savedEpisodeIds.contains(ep.id);

    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        boxShadow: DundaElevation.cardHigh,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 176,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DundaNetworkImage(
                  url: ep.imageUrl,
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        DundaColors.surfaceContainerHigh
                            .withValues(alpha: 0.55),
                        DundaColors.surfaceContainerHigh,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerLowest
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'NEW EPISODE • ${ep.publishedLabel.toUpperCase()}',
                          style: DundaTypography.labelSm(
                            color: DundaColors.primary,
                            fontWeight: FontWeight.w800,
                          ).copyWith(fontSize: 9.5),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '#1 TRENDING',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                          ).copyWith(fontSize: 9.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ep.showName} • ${ep.duration} • ${ep.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ep.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: PressableScaleButton(
                        pressedScale: 0.96,
                        onTap: () => _playEpisode(ep),
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: DundaElevation.cardLow,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isCurrent
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 20,
                                color: DundaColors.onPrimaryContainer,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isCurrent ? 'Pause Episode' : 'Play Episode',
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PressableScaleButton(
                        pressedScale: 0.96,
                        onTap: () => _toggleSaved(ep),
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: DundaElevation.cardLow,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isSaved
                                    ? Icons.offline_pin_rounded
                                    : Icons.download_for_offline_outlined,
                                size: 19,
                                color: isSaved
                                    ? DundaColors.primary
                                    : DundaColors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isSaved ? 'Saved' : 'Save (${ep.sizeLabel})',
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _autoSyncEnabled
                    ? DundaColors.primaryContainer
                    : DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
                boxShadow: DundaElevation.cardLow,
              ),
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
              Text(
                'Continue Listening',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w800),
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
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.key,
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

  Widget _buildMiniPlayer(_PodcastEpisode ep) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(18),
            boxShadow: DundaElevation.floatingPlayer,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9999),
                child: LinearProgressIndicator(
                  value: _miniProgress,
                  minHeight: 3,
                  backgroundColor: DundaColors.surfaceContainerHighest,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    DundaColors.primaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: DundaNetworkImage(
                      url: ep.imageUrl,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DundaPodcastPlayerScreen(
                              showTitle: ep.showName,
                              episodeTitle: ep.title,
                              durationLabel: ep.duration,
                              imageUrl: ep.imageUrl,
                            ),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ep.showName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 13),
                          ),
                          Text(
                            ep.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _miniProgress = (_miniProgress - 0.1).clamp(0.0, 1.0);
                      });
                    },
                    icon: const Icon(
                      Icons.replay_10_rounded,
                      color: DundaColors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.90,
                    onTap: () => setState(() => _isPlaying = !_isPlaying),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: DundaColors.primaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: DundaElevation.cardLow,
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: DundaColors.onPrimaryContainer,
                        size: 22,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _miniProgress = (_miniProgress + 0.1).clamp(0.0, 1.0);
                      });
                    },
                    icon: const Icon(
                      Icons.forward_30_rounded,
                      color: DundaColors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
