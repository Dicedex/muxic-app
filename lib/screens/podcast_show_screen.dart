import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import 'podcast_player_screen.dart';

class _ShowEpisodeItem {
  final String id;
  final String numberLabel;
  final String dateLabel;
  final String title;
  final String summary;
  final String duration;
  final String sizeLabel;
  final String category;
  final bool isCached;

  const _ShowEpisodeItem({
    required this.id,
    required this.numberLabel,
    required this.dateLabel,
    required this.title,
    required this.summary,
    required this.duration,
    required this.sizeLabel,
    required this.category,
    this.isCached = false,
  });
}

class DundaPodcastShowScreen extends StatefulWidget {
  final String showTitle;
  final String hostName;
  final String category;
  final String listeners;
  final double rating;
  final String imageUrl;

  const DundaPodcastShowScreen({
    super.key,
    this.showTitle = 'That Zed Podcast',
    this.hostName = 'Royce & K-Star',
    this.category = 'Music & Culture',
    this.listeners = '84K Fans',
    this.rating = 4.9,
    this.imageUrl = _defaultShowImageUrl,
  });

  static const String _defaultShowImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDnbdBFEHr58_ykE0A0u_Ve3le3L0Nif0h2dpg4D7HEiS2He8CI4sJmnwf7XG9jIPWV9E3B8wKEWDoeSBFSYSgwgRH3H0ZIg15Ac4C5hE2Dkk3CxdQOBfslllrdfrtYNNmf5DQ3_I8Eodjt1w5z1ZdhxmP74XQtAzZOZvzro0NiGcjejbP_PHnvL63oup8Dju83IeLl6qU_UpdwZ0AHToCLx-XpbSj3fZr9DjtDxFs';

  static const String _featuredEpImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCJD-ZV6CUOFYgzV7klrNSNSRWouNtMcqSUfFAl-dmvGALDeilLJgEObjeCNBdLcVflQyMRcSq8xhNOtr1T9EBFsq7xrqLQuN2VEBL_CngkrrAtzofstvzj7RquXNeFg1tsrs9hMxQTawRVHVOYq2kbB-8Gt-kBOlPvKkiU9vwQveJ4g9maOd86Zq85MCuS9i4a-m5NKqoqGLOZMYbdA1Aqdj9bfc9ZBhmuIro-yOY';

  static const String _host1ImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCew6al6y-A8ahG2CF59tHnpDcBMvWmbE_5trGK1uOnyFYLwz2PnvBvtbTFNiveVNHNnMbynIgMRNMDQjK6afXKcpJbD2vfE-cTkTMzjqem4AvJeHjkxmAouzX2Zf1kSp1WR5fRDfJ3bF0RDvlDTN4w1JF0dwE-x2TWYMCNBgX6zttbcyek3_1I0Fc0Y1Wl96wEraCMbBCWxRb0C9j0X5nXGhkP80DWRF3YyGPcdO4';

  static const String _host2ImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB1U5cHQzQXrmaLWu7I6v1bU8BVxXN0F9352FEcj31BcYe74lPPrt9hE2Q1WBAl85Pk0NGaqqpNhI-ghqf9oyX9h9c6pLPUv8wwM76awAR5zFUoW2G2kK4OQnf9a0Vejr1GI3oyvz5SM5ouxLsBHg_FOQoFiRPP9QHM3bKS3pDZ96x2SERn-UM0A0plVnLIfQAmAnou889wd1b2zK-OrHg0u4Y5JVrRUjN_n_fUZ9k';

  @override
  State<DundaPodcastShowScreen> createState() => _DundaPodcastShowScreenState();
}

class _DundaPodcastShowScreenState extends State<DundaPodcastShowScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isBookmarked = false;
  bool _isSubscribed = true;
  bool _alertsEnabled = true;
  bool _newestFirst = true;
  bool _isPlaying = true;
  bool _isMiniPlayerVisible = true;
  double _miniProgress = 0.38;
  String _selectedFilter = 'All';
  String _searchQuery = '';
  late _ShowEpisodeItem _activeEpisode;
  final Set<String> _cachedIds = {'ep_145'};

  static const List<String> _filters = [
    'All',
    'Specials',
    'Beats History',
    'Voice Notes',
    'Archive',
  ];

  static const List<_ShowEpisodeItem> _episodes = [
    _ShowEpisodeItem(
      id: 'ep_146',
      numberLabel: 'EPISODE 146',
      dateLabel: '2 DAYS AGO',
      title: 'The Reconciliation Era & 20 Years of Hip-Hop Legacy',
      summary:
          'An 80-minute peace summit on unreleased sessions, building labels, and the future of regional rap awards.',
      duration: '1h 24m',
      sizeLabel: '18 MB',
      category: 'Specials',
    ),
    _ShowEpisodeItem(
      id: 'ep_145',
      numberLabel: 'EPISODE 145',
      dateLabel: '4 DAYS AGO',
      title: 'Behind ‘Aweah’ with Yo Maps: From Dreams to Filling Stadiums',
      summary:
          'Breaking down the production behind the multi-million stream catalog and investing in young studio talent.',
      duration: '58m',
      sizeLabel: '14 MB',
      category: 'Beats History',
      isCached: true,
    ),
    _ShowEpisodeItem(
      id: 'ep_144',
      numberLabel: 'EPISODE 144',
      dateLabel: '1 WEEK AGO',
      title: 'Minibus Fares, City Hustle & The New Underground Sound',
      summary:
          'Morning commute realities and how viral street creators are directly shaping new club hits.',
      duration: '1h 12m',
      sizeLabel: '19 MB',
      category: 'Voice Notes',
    ),
    _ShowEpisodeItem(
      id: 'ep_143',
      numberLabel: 'EPISODE 143',
      dateLabel: '2 WEEKS AGO',
      title: 'Breaking Ceilings for Female MCs & Global Stages',
      summary:
          'From major nominations to championing women in Southern African hip-hop and lyrical precision.',
      duration: '51m',
      sizeLabel: '13 MB',
      category: 'Archive',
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
      Navigator.of(context).pushReplacementNamed('/podcasts');
    }
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: DundaTypography.bodyMd(color: DundaColors.onSurface),
          ),
          backgroundColor: DundaColors.surfaceContainerHighest,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  List<_ShowEpisodeItem> get _filteredEpisodes {
    final q = _searchQuery.trim().toLowerCase();
    final list = _episodes.where((ep) {
      final matchesCat =
          _selectedFilter == 'All' || ep.category == _selectedFilter;
      final matchesSearch = q.isEmpty ||
          ep.title.toLowerCase().contains(q) ||
          ep.summary.toLowerCase().contains(q) ||
          ep.numberLabel.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
    return _newestFirst ? list : list.reversed.toList();
  }

  void _playEpisode(_ShowEpisodeItem ep) {
    setState(() {
      _isMiniPlayerVisible = true;
      if (_activeEpisode.id == ep.id) {
        _isPlaying = !_isPlaying;
      } else {
        _activeEpisode = ep;
        _isPlaying = true;
        _miniProgress = 0.25;
      }
    });
  }

  void _toggleCache(_ShowEpisodeItem ep) {
    setState(() {
      if (_cachedIds.contains(ep.id)) {
        _cachedIds.remove(ep.id);
      } else {
        _cachedIds.add(ep.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;
    final filtered = _filteredEpisodes;
    final featured = _episodes.first;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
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
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildShowHero(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildAboutCard(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildPinnedEpisodeCard(featured),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildArchiveHeaderAndControls(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Text(
                        'No episodes match your filter.',
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildEpisodeCard(filtered[index]),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 112),
                  child: _buildCreatorsSection(),
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(topPadding),
          ),
          if (_isMiniPlayerVisible)
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomPadding + 14,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _buildMiniPlayer(),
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _goBack,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: DundaColors.onSurface,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.showTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _isBookmarked = !_isBookmarked);
                      DundaStateController.instance.toggleSavePodcast(
                        widget.showTitle.toLowerCase().replaceAll(' ', '_'),
                        customItem: DundaLibraryPodcastItem(
                          id: widget.showTitle.toLowerCase().replaceAll(' ', '_'),
                          title: widget.showTitle,
                          hostOrShow: widget.hostName,
                          category: widget.category,
                          durationLabel: 'Podcast Show',
                          imageUrl: widget.imageUrl,
                          isEpisode: false,
                        ),
                      );
                      _showFeedback(
                        _isBookmarked
                            ? 'Show bookmarked'
                            : 'Removed from bookmarks',
                      );
                    },
                    icon: Icon(
                      _isBookmarked ? Icons.check_rounded : Icons.add_rounded,
                      color: _isBookmarked
                          ? DundaColors.primary
                          : DundaColors.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showFeedback('Show link copied'),
                    icon: const Icon(
                      Icons.share_rounded,
                      color: DundaColors.onSurfaceVariant,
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

  Widget _buildShowHero() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final artSize = math.min(constraints.maxWidth, 320.0);
            return Container(
              width: artSize,
              height: artSize,
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(18),
                boxShadow: DundaElevation.cardHigh,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DundaNetworkImage(
                    url: widget.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          DundaColors.surface.withValues(alpha: 0.35),
                          DundaColors.surface.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: DundaElevation.cardLow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: DundaColors.onPrimaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'DUNDA ORIGINAL',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ).copyWith(fontSize: 9.5),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerLowest
                                .withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            '#1 TRENDING',
                            style: DundaTypography.labelSm(
                              color: DundaColors.secondary,
                              fontWeight: FontWeight.w800,
                            ).copyWith(fontSize: 9.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Text(
          widget.showTitle,
          textAlign: TextAlign.center,
          style: DundaTypography.headlineLg(
            color: DundaColors.onSurface,
          ).copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Hosted by ${widget.hostName}',
              style: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.verified_rounded,
              size: 17,
              color: DundaColors.primary,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: DundaColors.primary,
                ),
                const SizedBox(width: 3),
                Text(
                  '${widget.rating.toStringAsFixed(1)} (3.2k)',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              '•  ${widget.listeners}  •  146 Drops  •  ${widget.category}',
              style: DundaTypography.labelMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.7),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: DundaColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOW-DATA STREAMING',
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Optimized AAC+ (24–48kbps)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'LITE',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => setState(() => _isSubscribed = !_isSubscribed),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _isSubscribed
                        ? DundaColors.primaryContainer
                        : DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isSubscribed
                            ? Icons.check_rounded
                            : Icons.add_rounded,
                        size: 20,
                        color: _isSubscribed
                            ? DundaColors.onPrimaryContainer
                            : DundaColors.onSurface,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isSubscribed ? 'Subscribed' : 'Subscribe',
                        style: DundaTypography.titleSm(
                          color: _isSubscribed
                              ? DundaColors.onPrimaryContainer
                              : DundaColors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            PressableScaleButton(
              pressedScale: 0.92,
              onTap: () => setState(() => _alertsEnabled = !_alertsEnabled),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                  boxShadow: DundaElevation.cardLow,
                ),
                child: Icon(
                  _alertsEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: _alertsEnabled
                      ? DundaColors.primary
                      : DundaColors.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 10),
            PressableScaleButton(
              pressedScale: 0.92,
              onTap: () => _showFeedback('Show link copied'),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                  boxShadow: DundaElevation.cardLow,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: DundaColors.onSurface,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PressableScaleButton(
          pressedScale: 0.98,
          onTap: () {
            setState(() {
              for (final ep in _episodes.take(3)) {
                _cachedIds.add(ep.id);
              }
            });
            _showFeedback('Cached latest 3 episodes for offline playback');
          },
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              boxShadow: DundaElevation.cardLow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.download_for_offline_rounded,
                      size: 18,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Cache Latest 3 Episodes',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  '~72 MB',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'About the Show',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'TUE & FRI DROPS',
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'The raw, authentic pulse of street banter, comedy, and industry conversations with music trailblazers — deep interviews, commentary, and unfiltered pride.',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(height: 1.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _handlePill('@royce_zed'),
              _handlePill('@kstar_zm'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _handlePill(String handle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: DundaColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            handle,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedEpisodeCard(_ShowEpisodeItem ep) {
    final isCurrent = _activeEpisode.id == ep.id && _isPlaying;
    final isCached = _cachedIds.contains(ep.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: DundaColors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'FRESH IN THE VAULT • ${ep.numberLabel}',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(
              ep.dateLabel,
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            boxShadow: DundaElevation.cardHigh,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const DundaNetworkImage(
                      url: DundaPodcastShowScreen._featuredEpImageUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ep.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${ep.duration} • ${ep.sizeLabel} Lite',
                          style: DundaTypography.labelMd(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ep.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _playEpisode(ep),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            shape: BoxShape.circle,
                            boxShadow: DundaElevation.cardLow,
                          ),
                          child: Icon(
                            isCurrent
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: DundaColors.onPrimaryContainer,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCurrent ? 'Playing' : 'Play Now',
                            style: DundaTypography.labelMd(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Ultra-Lite AAC+ 32kbps',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _toggleCache(ep),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: DundaColors.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCached
                                ? Icons.offline_pin_rounded
                                : Icons.file_download_outlined,
                            color: isCached
                                ? DundaColors.primary
                                : DundaColors.onSurface,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _showFeedback('Added to queue'),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: DundaColors.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.queue_music_rounded,
                            color: DundaColors.onSurface,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArchiveHeaderAndControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All Episodes',
              style: DundaTypography.headlineLg(
                color: DundaColors.onSurface,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () => setState(() => _newestFirst = !_newestFirst),
              child: Row(
                children: [
                  Text(
                    _newestFirst ? 'Newest First' : 'Oldest First',
                    style: DundaTypography.labelMd(
                      color: DundaColors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            boxShadow: DundaElevation.cardLow,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: DundaTypography.bodyMd(color: DundaColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Search episodes, guests, topics…',
              hintStyle: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: DundaColors.onSurfaceVariant,
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              for (var i = 0; i < _filters.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Builder(
                  builder: (context) {
                    final f = _filters[i];
                    final isSelected = f == _selectedFilter;
                    return PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () => setState(() => _selectedFilter = f),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? DundaColors.primaryContainer
                              : DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: DundaElevation.cardLow,
                        ),
                        child: Text(
                          f == 'All' ? 'All (${_episodes.length})' : f,
                          style: DundaTypography.labelMd(
                            color: isSelected
                                ? DundaColors.onPrimaryContainer
                                : DundaColors.onSurface,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEpisodeCard(_ShowEpisodeItem ep) {
    final isCurrent = _activeEpisode.id == ep.id && _isPlaying;
    final isCached = _cachedIds.contains(ep.id);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCurrent
            ? DundaColors.surfaceContainerHigh
            : DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        boxShadow:
            isCurrent ? DundaElevation.cardHigh : DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          ep.numberLabel,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '•  ${ep.dateLabel}',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                        if (isCached)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Cached',
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondary,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9.5),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ep.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              PressableScaleButton(
                pressedScale: 0.92,
                onTap: () => _playEpisode(ep),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? DundaColors.primaryContainer
                        : DundaColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: Icon(
                    isCurrent
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: isCurrent
                        ? DundaColors.onPrimaryContainer
                        : DundaColors.onSurface,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ep.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ep.duration}  •  ${ep.sizeLabel}',
                style: DundaTypography.labelMd(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _toggleCache(ep),
                    icon: Icon(
                      isCached
                          ? Icons.download_done_rounded
                          : Icons.download_rounded,
                      size: 18,
                      color: isCached
                          ? DundaColors.primary
                          : DundaColors.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showFeedback('Episode link copied'),
                    icon: const Icon(
                      Icons.share_rounded,
                      size: 18,
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Creators & Sound Desk',
          style: DundaTypography.headlineMd(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildHostCard(
                name: 'Royce',
                role: 'Lead Host & A&R',
                imageUrl: DundaPodcastShowScreen._host1ImageUrl,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildHostCard(
                name: 'K-Star',
                role: 'Co-Host & Culture DJ',
                imageUrl: DundaPodcastShowScreen._host2ImageUrl,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHostCard({
    required String name,
    required String role,
    required String imageUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        children: [
          ClipOval(
            child: DundaNetworkImage(
              url: imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.titleSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            role,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _switchEpisode(int delta) {
    final idx = _episodes.indexWhere((e) => e.id == _activeEpisode.id);
    final nextIdx =
        ((idx < 0 ? 0 : idx) + delta + _episodes.length) % _episodes.length;
    setState(() {
      _activeEpisode = _episodes[nextIdx];
      _isPlaying = true;
      _isMiniPlayerVisible = true;
    });
  }

  void _openEpisodePlayer() {
    Navigator.of(context).push(
      DundaPodcastPlayerScreen.buildRoute(
        showTitle: widget.showTitle,
        hostName: 'Hosted by ${widget.hostName}',
        episodeTitle: _activeEpisode.title,
        durationLabel: _activeEpisode.duration,
        imageUrl: widget.imageUrl,
      ),
    );
  }

  Widget _buildMiniPlayer() {
    return GestureDetector(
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
          _openEpisodePlayer();
        } else if (velocity > 220) {
          setState(() {
            _isPlaying = false;
            _isMiniPlayerVisible = false;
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
                        onTap: _openEpisodePlayer,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: DundaNetworkImage(
                            url: widget.imageUrl,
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
                          onTap: _openEpisodePlayer,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _activeEpisode.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.showTitle} • ${_activeEpisode.duration}',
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
                        onTap: () => setState(() => _isBookmarked = !_isBookmarked),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            _isBookmarked
                                ? Icons.check_rounded
                                : Icons.add_rounded,
                            color: _isBookmarked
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
                              _isMiniPlayerVisible = false;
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
