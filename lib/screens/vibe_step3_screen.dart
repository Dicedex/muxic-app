import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';

class _Step3GenreChipModel {
  final String label;
  bool isSelected;

  _Step3GenreChipModel({
    required this.label,
    required this.isSelected,
  });
}

class _Step3ArtistCardModel {
  final String name;
  final String imageUrl;
  bool isSelected;

  _Step3ArtistCardModel({
    required this.name,
    required this.imageUrl,
    required this.isSelected,
  });
}

class _Step3StationModel {
  final String id;
  final String name;
  final String frequency;
  final String subtitle;
  final IconData icon;

  const _Step3StationModel({
    required this.id,
    required this.name,
    required this.frequency,
    required this.subtitle,
    required this.icon,
  });
}

/// Screen 15: Dunda — Step 3 / 3 ("What's Your Current Vibe?") Onboarding Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_blank code.
class DundaVibeStep3Screen extends StatefulWidget {
  const DundaVibeStep3Screen({super.key});

  @override
  State<DundaVibeStep3Screen> createState() => _DundaVibeStep3ScreenState();
}

class _DundaVibeStep3ScreenState extends State<DundaVibeStep3Screen> {
  late final List<_Step3GenreChipModel> _genres;
  late final List<_Step3ArtistCardModel> _artists;
  int _selectedStationIndex = 0;

  static const List<_Step3StationModel> _stations = [
    _Step3StationModel(
      id: 'flava',
      name: 'Flava FM',
      frequency: '87.7',
      subtitle: 'Kitwe • Copperbelt • Urban Youth Hits',
      icon: Icons.radio_rounded,
    ),
    _Step3StationModel(
      id: 'phoenix',
      name: 'Phoenix FM',
      frequency: '89.5',
      subtitle: 'Lusaka • News, Talk • Live Call-In',
      icon: Icons.sensors_rounded,
    ),
    _Step3StationModel(
      id: 'qfm',
      name: 'Q-FM',
      frequency: '89.1',
      subtitle: 'Lusaka • Top 40 African Urban Rhythm',
      icon: Icons.cloud_upload_outlined,
    ),
    _Step3StationModel(
      id: 'hotfm',
      name: 'Hot FM',
      frequency: '87.7',
      subtitle: 'Nationwide • Lusaka Morning Drive',
      icon: Icons.podcasts_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _genres = [
      _Step3GenreChipModel(label: 'Zed Beats / Kalindula', isSelected: true),
      _Step3GenreChipModel(label: 'Amapiano Log Drum', isSelected: true),
      _Step3GenreChipModel(label: 'Copperbelt Hip-Hop', isSelected: true),
      _Step3GenreChipModel(label: 'Afrobeats Global', isSelected: false),
      _Step3GenreChipModel(label: 'Gospel & Uplift', isSelected: false),
      _Step3GenreChipModel(label: 'R&B Smooth', isSelected: false),
      _Step3GenreChipModel(label: 'Dancehall / Zed Reggae', isSelected: false),
    ];

    _artists = [
      _Step3ArtistCardModel(
        name: 'Yo Maps',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuC86cjuZm9IOATxczWSigEMclJYwvKmr6fI2uQmjxa_s5Kg37ytDHnBvJgYnTi4vFXStyYlJ7Q0AvTIsxrX3PLaM4PsoRLoK2_0B16ifAlXTrHNcdE10CjqPwNes7oUnNdv2nEykovfZF8pARwjl_C_tDyN8N0DE2e0hLQl251D0XE45X1xft9C8RHVwyGlfkJh4foVi1-_vga1WpRzPBODTGyiNgswZZ5MHouAUvQ',
        isSelected: true,
      ),
      _Step3ArtistCardModel(
        name: 'Chef 187',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCSAWkfACvp--5LqZH7OEc88Y2o1BAfekDYNNeFIP7fzxkP1D3Pc_-FFg55wwrJnjo1_XTiVVteRSQ5jw6yhErJ56Hd_TNuuteoxOiXL6me2nJNBppLvxyOBpUsQQ1PiST1hMUxmjfLSUn0boBCyDJ5YpLtHi6UzB7m14cOGi9TH1fPnUAn8c773HJiLXniDp2BMqG0oxKxTLW5PY-wClKk4dgNHFVEu3pf1pZcBLU',
        isSelected: true,
      ),
      _Step3ArtistCardModel(
        name: 'Towela Kaira',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBOYOYyjLbH1Tx0BWr93KD-zMcPPHFodiNdEs5AHgcTSxe7qWBMYIuJPajl45AeUt9oUL_j_WfJ2XgtlkudZf9B9dnUpBhC9TDE0zrPQjWHPOC4dku8qxJRJqVhx7CsplEdlgCG4S7FGgZjDWIJDdc4gzFqHSBxVkO1wM0tXquvxtMJlmTwHKdlaTqNPOpafgOxNERVyTQEKb122o3OrCjDFTnjOMq2jaM20gDyxms',
        isSelected: false,
      ),
      _Step3ArtistCardModel(
        name: 'Slapdee',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDphZolRFB77c9ZNCK9zJ5uXH25DD03-xtij9fGjVO3DiHJQi_pZxKRIilHm3ThVGKLZwTjyISZGOm1TIt2ddWoIj3pVZD3vHfzRMyzB62PGWNLpF7sTxvvKWHcz3VFe5ooMScJM2curWV6T705BOu1F2BO8CifYsMmpAG7igpNkGZNmDBq1SlaZ86_sLl84OvkkTw-NhZOrUQ91LSHExHn4y3cqeT7mGbn76lDwSc',
        isSelected: false,
      ),
      _Step3ArtistCardModel(
        name: 'Macky 2',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDrFW1cemTeBXIYLodv1dblR8Yuw_C4x8tGf85d_o8U495X5YCN9eb0pv4GqujVARde-LecD0m9V1XLpi97EnQzmWJ_mqXmpKwxbMFtcJnHSzSefZZvolYziIdHTlCrmVetUG0gr9N1fZPd5DTkvg-5098xVvVKzZimwRKDSDVyaZ5NjeKK8ytM0Mgt1dxaoPUM_Eet5uPucqhKLV-98aU8PDRj6xSwfvbsxCtynPU',
        isSelected: false,
      ),
      _Step3ArtistCardModel(
        name: 'Chanda Na Kay',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDXxMGnRoe6Qmcgz0bo1kHFlwLLErt6-S-9Mc5y6k1YE99JwE6SD5_o2VGQviURmwPSDQ6h96gGyNN-3FEtmCjgoW7h2xDywXclaOscFDA_XYgTqX68d-Yl9rHeGMMyaI8keCk8Ht22I9mAOPv-NRRibz6SILD2BTmmu9W5ssFICNrngYiSSIb-WEL1VelCkRdPRdnjJ518lBJDh8BFe8uxWd8WGU_dFHipWAKeOco',
        isSelected: false,
      ),
    ];
  }

  int get _totalSelectedCount {
    final gCount = _genres.where((g) => g.isSelected).length;
    final aCount = _artists.where((a) => a.isSelected).length;
    return gCount + aCount;
  }

  void _toggleGenre(int index) {
    setState(() {
      _genres[index].isSelected = !_genres[index].isSelected;
    });
  }

  void _toggleArtist(int index) {
    setState(() {
      _artists[index].isSelected = !_artists[index].isSelected;
    });
  }

  void _selectStation(int index) {
    setState(() {
      _selectedStationIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Area (`flex flex-col flex-1 w-full bg-surface pt-safe pb-safe` -> `pb-32`)
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding,
                bottom: bottomPadding + 148, // pb-32 + safe area
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top App Bar & Onboarding Progress
                  _buildTopBarAndHeader(),

                  // 2. Interactive Content Form Area
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16), // px-margin
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Section 1: Genres
                        _buildGenresSection(),
                        const SizedBox(height: 24), // gap-space-xl

                        // Section 2: Featured Local Artists
                        _buildFeaturedArtistsSection(),
                        const SizedBox(height: 24), // gap-space-xl

                        // Section 3: Preferred Live FM Broadcast
                        _buildPreferredStationSection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Persistent Floating Bottom Action Bar (`fixed bottom-0 left-0 right-0 p-margin bg-surface-container/95 backdrop-blur-lg z-30 shadow-2xl`)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildFloatingBottomActionBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  /// 1. Top App Bar & Onboarding Progress
  Widget _buildTopBarAndHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-margin
        right: 16,
        top: 12, // pt-space-md
        bottom: 12, // mb-space-md
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Progress Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button (`w-10 h-10 rounded-full bg-surface-container`)
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context)
                        .pushReplacementNamed('/onboarding-step2');
                  }
                },
                child: Container(
                  width: 40, // w-10
                  height: 40, // h-10
                  decoration: const BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 18, // text-headline-md
                    color: DundaColors.onSurface,
                  ),
                ),
              ),

              // 3-Segment Progress Indicator (`max-w-[140px] px-space-sm`)
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, // px-space-sm
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 6, // h-1.5
                              decoration: BoxDecoration(
                                color: DundaColors.primary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4), // gap-space-xs
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: DundaColors.primary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: DundaColors.primary,
                                borderRadius: BorderRadius.circular(9999),
                                boxShadow: [
                                  BoxShadow(
                                    color: DundaColors.primary
                                        .withValues(alpha: 0.45),
                                    blurRadius: 4,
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

              // Step 3 / 3 Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, // px-space-sm
                  vertical: 4, // py-1
                ),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'STEP 3 / 3',
                  style: DundaTypography.labelSm(
                    color: DundaColors.primary,
                    letterSpacing: 0.10 * 10, // tracking-widest
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // gap-space-sm + mt-space-sm

          // Header Block
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 16, // text-title-sm
                color: DundaColors.secondary,
              ),
              const SizedBox(width: 4), // gap-space-xs
              Text(
                'FINAL STEP',
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  letterSpacing: 0.05 * 10, // tracking-wider
                ),
              ),
            ],
          ),
          const SizedBox(height: 4), // mb-1
          Text(
            "What's Your Current Vibe?",
            style: DundaTypography.displayLgMobile(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4), // mt-1
          Text(
            'Pick at least 3 favorites so we can build your Dunda mix.',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Section 1: Top Zambian & African Genres (`#genre-grid`)
  Widget _buildGenresSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Top Zambian & African Genres',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Tap to pick',
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // gap-space-md
        Wrap(
          spacing: 8, // gap-space-sm
          runSpacing: 8,
          children: [
            for (int i = 0; i < _genres.length; i++)
              _buildGenreChip(_genres[i], () => _toggleGenre(i)),
          ],
        ),
      ],
    );
  }

  Widget _buildGenreChip(_Step3GenreChipModel chip, VoidCallback onTap) {
    final isSelected = chip.isSelected;
    return PressableScaleButton(
      pressedScale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 12, // px-space-md
          vertical: 8, // py-2
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.primaryContainer
              : DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(
                Icons.check_circle_rounded,
                size: 16, // text-title-sm
                color: DundaColors.onPrimaryContainer,
              ),
              const SizedBox(width: 4), // gap-space-xs
            ],
            Flexible(
              child: Text(
                chip.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelMd(
                  color: isSelected
                      ? DundaColors.onPrimaryContainer
                      : DundaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section 2: Featured Local Artists
  Widget _buildFeaturedArtistsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Featured Local Artists',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.graphic_eq_rounded,
                  size: 16,
                  color: DundaColors.primary,
                ),
                const SizedBox(width: 4), // gap-1
                Text(
                  'Trending Now',
                  style: DundaTypography.bodySm(
                    color: DundaColors.primary,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12), // gap-space-md
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 8), // pb-2
          child: Row(
            children: [
              for (int i = 0; i < _artists.length; i++) ...[
                if (i > 0) const SizedBox(width: 12), // gap-space-md
                _buildArtistCard(_artists[i], () => _toggleArtist(i)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArtistCard(_Step3ArtistCardModel artist, VoidCallback onTap) {
    final isSelected = artist.isSelected;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 96, // w-24
        child: Column(
          children: [
            // Avatar Ring & Badge (`relative w-20 h-20 rounded-full p-1`)
            SizedBox(
              width: 80, // w-20
              height: 80, // h-20
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 80,
                    height: 80,
                    padding: const EdgeInsets.all(4), // p-1
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          isSelected ? null : DundaColors.surfaceContainerHigh,
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [
                                DundaColors.primary,
                                DundaColors.primaryFixed,
                              ],
                            )
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color:
                                    DundaColors.primary.withValues(alpha: 0.20),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipOval(
                      child: Opacity(
                        opacity: isSelected ? 1.0 : 0.80,
                        child: Container(
                          color: DundaColors.surfaceContainerHighest,
                          child: Image.network(
                            artist.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person_rounded,
                              size: 32,
                              color: DundaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom-right badge (`-bottom-1 -right-1 w-6 h-6 rounded-full`)
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24, // w-6
                      height: 24, // h-6
                      decoration: BoxDecoration(
                        color: isSelected
                            ? DundaColors.primaryContainer
                            : DundaColors.surfaceContainer,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isSelected ? Icons.check_rounded : Icons.add_rounded,
                        size: 14, // text-body-sm
                        color: isSelected
                            ? DundaColors.onPrimaryContainer
                            : DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8), // mt-2
            Text(
              artist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DundaTypography.labelMd(
                color: isSelected
                    ? DundaColors.onSurface
                    : DundaColors.onSurfaceVariant,
              ),
            ),
            Text(
              isSelected ? 'Following' : 'Follow',
              textAlign: TextAlign.center,
              style: DundaTypography.bodySm(
                color: isSelected ? DundaColors.primary : DundaColors.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section 3: Preferred Live FM Broadcast (`#station-group`)
  Widget _buildPreferredStationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferred Live FM Broadcast',
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ),
                  ),
                  Text(
                    'Default station for 1-tap live transit tuning',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // FM Studio Pill
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8, // px-2
                vertical: 2, // py-0.5
              ),
              decoration: BoxDecoration(
                color: DundaColors.secondaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PingDot(
                    size: 8, // w-2 h-2
                    color: DundaColors.onSecondary,
                  ),
                  const SizedBox(width: 4), // gap-1
                  Text(
                    'FM STUDIO',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.05 * 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // gap-space-md
        for (int i = 0; i < _stations.length; i++) ...[
          if (i > 0) const SizedBox(height: 8), // gap-space-sm
          _buildStationCard(
            station: _stations[i],
            isSelected: _selectedStationIndex == i,
            onTap: () => _selectStation(i),
          ),
        ],
      ],
    );
  }

  Widget _buildStationCard({
    required _Step3StationModel station,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12), // p-space-md
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.surfaceContainerHigh
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12), // rounded-xl
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 48, // w-12
                    height: 48, // h-12
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(8), // rounded-lg
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      station.icon,
                      size: 22, // text-headline-lg
                      color: isSelected
                          ? DundaColors.secondary
                          : DundaColors.outline,
                    ),
                  ),
                  const SizedBox(width: 12), // gap-space-md
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                station.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8), // gap-2
                            Text(
                              station.frequency,
                              style: DundaTypography.labelFreq(
                                color: isSelected
                                    ? DundaColors.secondary
                                    : DundaColors.outline,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          station.subtitle,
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
            // Station Radio Indicator (`w-6 h-6 rounded-full`)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24, // w-6
              height: 24, // h-6
              decoration: BoxDecoration(
                color: isSelected
                    ? DundaColors.secondaryContainer
                    : DundaColors.surfaceVariant,
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check_rounded,
                size: 16, // text-title-sm
                color:
                    isSelected ? DundaColors.onSecondary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Persistent Floating Bottom Action Bar (`fixed bottom-0 left-0 right-0 p-margin bg-surface-container/95 backdrop-blur-lg z-30 shadow-2xl`)
  Widget _buildFloatingBottomActionBar(double bottomPadding) {
    final total = _totalSelectedCount;
    final isReady = total >= 3;
    final counterLabel = isReady
        ? '$total Selected • Feed Ready!'
        : '${3 - total} more needed to generate mix';

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: EdgeInsets.only(
            left: 16, // p-margin
            right: 16,
            top: 16,
            bottom: bottomPadding + 16,
          ),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer.withValues(alpha: 0.95),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Floating Counter & Delight Pill
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4), // px-space-xs
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, // px-space-sm
                        vertical: 4, // py-1
                      ),
                      decoration: BoxDecoration(
                        color: isReady
                            ? DundaColors.primaryContainer
                                .withValues(alpha: 0.20)
                            : DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8, // w-2
                            height: 8, // h-2
                            decoration: const BoxDecoration(
                              color: DundaColors.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6), // gap-1.5
                          Text(
                            counterLabel,
                            style: DundaTypography.labelSm(
                              color: isReady
                                  ? DundaColors.primary
                                  : DundaColors.onSurface,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.025 * 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.offline_bolt_rounded,
                          size: 16, // text-title-sm
                          color: DundaColors.primary,
                        ),
                        const SizedBox(width: 4), // gap-1
                        Text(
                          'Low-Data Mode Active',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // gap-space-sm

              // Primary Launch CTA (`#launch-cta`)
              IgnorePointer(
                ignoring: !isReady,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isReady ? 1.0 : 0.60,
                  child: PressableScaleButton(
                    pressedScale: 0.95,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                      Navigator.of(context)
                          .pushNamedAndRemoveUntil('/home', (route) => false);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, // px-space-lg
                        vertical: 14, // py-3.5
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.primaryContainer,
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(
                            color: DundaColors.primaryContainer
                                .withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'Open My Music Feed',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.headlineMd(
                                color: DundaColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8), // gap-2
                          const Icon(
                            Icons.bolt_rounded,
                            size: 18, // text-headline-md
                            color: DundaColors.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8), // gap-space-sm

              // Subtext
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                  children: [
                    const TextSpan(text: 'Builds your '),
                    TextSpan(
                      text: '“Lusaka Commute Mix”',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                    const TextSpan(text: ' instantly'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
