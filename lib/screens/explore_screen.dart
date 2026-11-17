import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

class DundaExploreScreen extends StatefulWidget {
  const DundaExploreScreen({super.key});

  @override
  State<DundaExploreScreen> createState() => _DundaExploreScreenState();
}

class _ChartTrackData {
  final int rank;
  final String title;
  final String artist;
  final String imageUrl;
  final int? rankDelta; // positive = up, negative = down, null = steady (━)
  final String? extraSubLabel;

  const _ChartTrackData({
    required this.rank,
    required this.title,
    required this.artist,
    required this.imageUrl,
    this.rankDelta,
    this.extraSubLabel,
  });
}

class _BeatmakerData {
  final String name;
  final String subtitle;
  final String imageUrl;
  final Color badgeBg;
  final Color badgeFg;
  final IconData badgeIcon;

  const _BeatmakerData({
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.badgeBg,
    required this.badgeFg,
    required this.badgeIcon,
  });
}

class _GenreTileData {
  final String badgeText;
  final Color badgeTextColor;
  final IconData? trailingBadgeIcon;
  final String title;
  final Color titleColor;
  final List<Color> gradientColors;
  final String imageUrl;

  const _GenreTileData({
    required this.badgeText,
    required this.badgeTextColor,
    this.trailingBadgeIcon,
    required this.title,
    required this.titleColor,
    required this.gradientColors,
    required this.imageUrl,
  });
}

class _DundaExploreScreenState extends State<DundaExploreScreen>
    with SingleTickerProviderStateMixin {
  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _profileAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const List<String> _filterPills = [
    'All',
    'Zed Beats',
    'Producers',
    'Campus Hits',
    'Lyrics',
    'Podcasts',
  ];

  static const List<String> _trendingTags = [
    '#YoMaps',
    '#ZedHipHop2025',
    '#Chef187',
    '#MwanaWakuChipata',
    '#MoMoBeats',
  ];

  static const List<_ChartTrackData> _top20ZambiaTracks = [
    _ChartTrackData(
      rank: 1,
      title: 'Aweah (Acoustic VIP)',
      artist: 'Yo Maps',
      rankDelta: 2,
      extraSubLabel: '+4.8k',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBFZm9dhmuflKrhBSoFzldl8DRVGZ7ZlZN2JEEed0iA25esUx-f-i7FhEXh62AEACEkExoROgpT-LYPPSMVyboqdXOmxg6xJNNO7tgCcb6vuYfwiR3Phm3kZXqurbWK0NnCYx4Ht-fPuNIxDLerh3SWZuQVK8j_mrXeJ2sCpIUySHzksfM9sgEQb9cjct0awqmekvOtbKQvkNX5Mc8tDviUk24f2zde1olY8nBOhCE',
    ),
    _ChartTrackData(
      rank: 2,
      title: 'Ba Yubu',
      artist: 'Chef 187',
      rankDelta: null,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBZJIJWXGW_LMXTh1fvLnvu2QSCxPMOxZ0m9rYaYhjQZEvMG5yrRvb7g2Tm7CfwVuSEivRet896Ut-10X9U1crbzD5b83gea8ShSSMm7-eNch4nxZ3hV04O8Li7FSU3Er6AN-L-FgPiwMwaleMcuwMQEORy8jpScoVR-y5z2IYzQzP3dcMRTW0tjf_19ibuLO6IRNGZoGxg0DWkoO2MOLQDt7RD1pTHYhPm8w4GcfU',
    ),
    _ChartTrackData(
      rank: 3,
      title: 'Blessings',
      artist: 'Pompi',
      rankDelta: 1,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBcdCEMGr_pwwedMERGqT73RNE7OI2g9ER4zFCpeeh5tT8wwxKKFaYHx2ICB1hT9UrDG8JLVQN9yA1vRr51xM0B4msJc62qBAdfA_Dck_uYsorURO5wZTchIWYIx85RUPxtIb467fOKj7dApeD-lGb8DpMcgiSthLTIk2pDMje6gW11N6JCytmXnqwCkJUISB-uKUo1utr4CWHRVHtv1lwCCuD0SD_q29VmHCXSglo',
    ),
  ];

  static const List<_ChartTrackData> _campusHitsTracks = [
    _ChartTrackData(
      rank: 1,
      title: 'Fwedede',
      artist: 'Dizmo ft. Jae Cash',
      rankDelta: 4,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA3t5VRrEgHY5zCwXD1-9qNLJ5Bp211h2OELe6vFIpmoWGLud4YFJCPil4PQAYbtO6jRUOnAdtNJjhDmfH0PmzLflRFFpQrQRfC3lR81l-KKAwT4OPR0ggsEyV288vVH3o6hShMO-1pVfynE_o-pKxc_jshOp941A7kaUvytkpa5nIzrgpXq6ZBbUVwZLaQ6d6YjYXIfOda1zSNJwfeB2_wtKVzMuHJXz0-eAvxs5c',
    ),
    _ChartTrackData(
      rank: 2,
      title: 'So Chabe',
      artist: 'Vinchenzo',
      rankDelta: -1,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAdpugiVB0KlGUaYzMm5uCalyj754HFzapKBzybUH5l6xgd0BSKczWujrlFKBsfxQsOtWem3NO2JsNkJojGVu07mwYqUIyvTxPG-FMDhcoQWv7fg7rUOVZ7eNxBXZ7cDspMk551uHe0qUIX6r1ynBowAyGdjCr_A1oEi7poIBdsY3JBXRNG6a8iQhfdxuqT7UwzXG5m2ojfZwLN_MWXfZ4SPQF2egfn5jmeH41ImP8',
    ),
    _ChartTrackData(
      rank: 3,
      title: 'Level 1',
      artist: 'Blood Kid',
      rankDelta: 2,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBC65EzlWwNhG10h0_Ro1pItZlBkj4GNqxcm54vaCLhBFN5YEBHCV6DMC1M_gojJMZO_Xc4DDNLG0s2Q4i6LXA2PNYA_NvF1CUpJcCXKYD9yVTFMJE2AfjKCkUSDSePjVM2ZJZFWnHnqbuko4VTYfx_CdK0QhDkd33QKzEf6KDoBUuH11Bc-fpvBBJXQNpxFNDRS2bE4rcHi856BMbOo5GwIKIdax3SXpARTqbm1zo',
    ),
  ];

  static const List<_ChartTrackData> _copperbeltAnthemsTracks = [
    _ChartTrackData(
      rank: 1,
      title: 'Kitwe Night Shift',
      artist: 'Chanda Na Kay',
      rankDelta: 3,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB8bCddoysrP_Rf1bJePd1snSyq0D2li_eTb8--dCZ-mh4AeEzoy7pbWIOZNvh84TJN7JPSbslecg0Pf_VQ5x4A_inY16ia8w2Rq80Sbq9EKE6GvtQ5aTXqmaKFKfHyuUfkVjegUokSV8NPFSbEXeG51fQlGyDj2NljR5TXh5o-MdVV86xqcpUitnVbBwxt89L0UAr9Os8O4xpb8S-0_rfjnEQqHDDpep4xvYoMYVI',
    ),
    _ChartTrackData(
      rank: 2,
      title: 'Ama Yard',
      artist: 'Y Celeb',
      rankDelta: null,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAPB05q0m0YMTg2r5Tkd1mOAxEuBd-La08UEswmEUnEmntWtH6o2H5h-BbuoxXffX7mJuLwuXXgp8UaR6D6HxF1lHmbv31oWCIs3MIZxOaVR4zoWdZmjoE5Z2TlmSHbvQUtWMYvkZNec_HXX56Tv0b3OnxlEdeD6XzlOu7jXPdpItBJ3YPba-v1Bfc7Ss_eaXvBhGZZywlj6EULm-9rfjLnfTG8iUgGikYZUlVATeY',
    ),
    _ChartTrackData(
      rank: 3,
      title: 'Ku Wire',
      artist: '737 Boys',
      rankDelta: 1,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAGsWeqRGgJvLM0nl21rQ0hEITB3w8k7YyBe39YzXwLBMxpswVgbgiqokAp_EDOAmjHI3rtfcbSFKQ6BFFce0yqfYfOZRYpcs45X1DzlxRs_d3qWnI2ytsCerLp3TxTP3c2gFj6D1L5DYQLYFItWWJYLCvQugV1a4rW7fYKLgE-YorTrp61JF09TtI5ogOHlX5NDTnCyf93uw6z9BRFjPLVUvusgjEfWpv1s5NIpCk',
    ),
  ];

  static const List<_BeatmakerData> _beatmakers = [
    _BeatmakerData(
      name: 'Mr Stash',
      subtitle: '42 Hit Tracks',
      badgeBg: DundaColors.primaryContainer,
      badgeFg: DundaColors.onPrimaryContainer,
      badgeIcon: Icons.equalizer_rounded,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBnd7n84FtVUogMAgfIq9WzCv43m7bxt0xbNmIeSO3v8mV7AV008_rFrbeXNJFF0QmmVWgfRFWByAhghIJJfLrQ2Q0UWPLAM_yJgFQXh3pSGOxsR8sgofEbADa8_yAQexgyDNm90PfMERFTzOUD409k5ENUhbHP0q5HKAclqtR-AM8JChhXjI_gM0WKacCIuClLEK8Df_26LCnWXMzwXCfii0CYZDtVKbxrxgyEVfs',
    ),
    _BeatmakerData(
      name: 'Mag44',
      subtitle: 'Radio Cafe',
      badgeBg: DundaColors.secondaryContainer,
      badgeFg: DundaColors.onSecondary,
      badgeIcon: Icons.mic_rounded,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBA1ejx5x3tbseV-O0K1mFf67T7mXsctZQZPZA06sIVkExY0-4N8Oof3CBySVjwES0zfudrvLBuB6vQWS8FstQdgUOZucETlT1_JF1KTjMyC409V6bDOaXCij7Ulwjujvy8Um4_GiyQB_o9eLx3WeQK-GdxCyaE0E460EjwOph_36S5g-DFErU66A_MF4F6iH2MWQmkREiB1o79I5bEBl29VfWLmaRfNou9nuJrrEU',
    ),
    _BeatmakerData(
      name: 'Kid Xoldier',
      subtitle: 'Amapiano Zed',
      badgeBg: DundaColors.primaryContainer,
      badgeFg: DundaColors.onPrimaryContainer,
      badgeIcon: Icons.piano_rounded,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB0k23aCFhZ4Ya1NPMaOXurr9BR7vWzowsU-p5nSnNFsgv2xx232PmacNP1NjJ7a32iEt-oWG3NMGFcnrzDzDoCy9vZEU2y5OOY9GTok1ehQok7-onNLKPlJmWlJEQUA9kr27e23Oq9oYeJQvtKSyBUOx-ObmyhyIe5B_xaS37D98l6kWDgp0XBzruZRAHxK2xDpjRkmz0SLjwP1SR8qiPhjJe5XZo8cT-qj_itglo',
    ),
    _BeatmakerData(
      name: 'Shom-C',
      subtitle: 'Dancehall',
      badgeBg: DundaColors.surfaceContainerHighest,
      badgeFg: DundaColors.primary,
      badgeIcon: Icons.speaker_rounded,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCVHChhQJ3_9Pn_OLxRfEn49FU5jDLygtDoNKExmUNloHw0hEuZSZxZ8mClewBmPz4FpmGnDmpbM0SNoKmmXLP9vrx9f_ezbOuoCuWCTfLKtM_vXhP0U4UgGNYe-xwo2iDS1st4xLfanQRKeAoAgl1k5jFClsUcGL5Z7w0nV-iCquDe5elFMcZE1KwUr4xC-K_HYypclwEbF9e-c0WxgkMOch_k9JaC0d_vbA6bsj8',
    ),
    _BeatmakerData(
      name: 'Miles',
      subtitle: 'XYZ Vault',
      badgeBg: DundaColors.primaryContainer,
      badgeFg: DundaColors.onPrimaryContainer,
      badgeIcon: Icons.tune_rounded,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAGLbYaaX0YEKhQBhWZl3vcGIhN44qntyk79lZBqAg1_Q7lsEglkHH1x90PDwsWG9l2uPG8EsimNUYCB9Nvna1vYjEf68Q8IweWOJjc8hJyJQgpAFKWQVWcrHpeGru2RCztJkVsNRkMTbCgTZnI0Atrqllre6TYYzd-v7kcI53j3gIWS-xVuw-VaXSZfr4ubP1m-R7Wtd328q-UiFzN9imy-b6uJKSYmqTGzb4kdck',
    ),
  ];

  static final List<_GenreTileData> _genreTiles = [
    _GenreTileData(
      badgeText: 'Homegrown',
      badgeTextColor: DundaColors.primaryContainer,
      title: 'Zed Beats & Kalindula',
      titleColor: DundaColors.onPrimaryContainer,
      gradientColors: [
        const Color(0xFF047857), // emerald-700
        DundaColors.primaryContainer.withValues(alpha: 0.80),
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuD4fldyF9L3abWj2Q6R3WEylT2WDwYpdK-3caIR3tGiyCDtOL_l8Rv50UAibOoiH0VfRWM7p8gTMMNWeYrLUDBpDP_21P_u4WtHcOJH5N1gaAG_58a2_vZZr448PFUq0IyyWLIbMWER3Rj_SIIiN9wv5ONts4T61_1Vyt4Hbym62sk73bbrRTpmXEa8hSsuqhWQrL-I1mHIppo0KecVo8vDdpNMKXOuEUXloMQVrAg',
    ),
    const _GenreTileData(
      badgeText: 'Continental',
      badgeTextColor: DundaColors.secondaryFixed,
      title: 'Afrobeats & Pan-African',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFFD97706), // amber-600
        DundaColors.secondaryContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCY7XV_JgjtL3Z-mCHKCEOgvugXvlreLAF5lspx8JSfsCcepy_bcSjidOIBOlZTaggO0TavQF1ZQNPKNL-4ly99TAV_K7NX80dxQ1qTfT0EHapgiYScCtjBiVdMACzogrFyFeI9w-tLrZY9WuczDa2xjDe3K1lvvAQP60K4DSi8KF660TwGORJISK4B2iHNv5xqYZI8agMewneQA3qiYkbORft9DTsZSMMzlT8c36w',
    ),
    const _GenreTileData(
      badgeText: 'Log Drum',
      badgeTextColor: DundaColors.primary,
      title: 'Amapiano Groove',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFF6B21A8), // purple-800
        DundaColors.surfaceContainerHigh,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB4tzLOX3sFJ5jjhHXz-uIn3zklGHJ7_QbPsPtQZXIFon7NF7nnESoh4l7KFQnFk5Wf72NGm8DlLGNphD6mrVkytD_VmiAjeIobZ1HkhhWXggTOr6e0YKXEnlLUXHaxsXEiNg6jlSJai8Z-DDYgeae_qC6yWxWaF1JFm1mTV-6dCS3iTTgHlczLaF5Eze2wpi4tDQe3y5xZETb3KWrUPM_7htO9a11ac2PHbQ9nvnU',
    ),
    const _GenreTileData(
      badgeText: 'Bars & Rhymes',
      badgeTextColor: DundaColors.tertiaryFixed,
      title: 'Zed Hip-Hop & Drill',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFF991B1B), // red-800
        DundaColors.surfaceContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCLYK0An70lVeBH2XCkOyVe0ePhAiU9tD0f2w0jNNw9aX4JxXyuWXsWXDB-K0D8VOc3LLmAgF4sNPKUjC4nPu18BuZAkboGya-CgkKgel6OfMKF_IfDLUKUjQUVOAgZt1m7JZ0OlQ7GNBHodNWgyj8bnjy_ALMOX8Dm8XOwQ45GGGaNIJF7VHgphQgesh33PyIk32qc-Ml3JhsEGIik-3YK9zRYh7q0GwDWFSX0Mj8',
    ),
    const _GenreTileData(
      badgeText: 'Inspiration',
      badgeTextColor: DundaColors.primaryFixed,
      title: 'Gospel & Soul Uplift',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFF0F766E), // teal-700
        DundaColors.surfaceContainerHigh,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyIy8RxHTUuyRxjw87MceXj7QZJ2WwpwEgWUg0uVlfVvkFuFU2Da6wV4T7xYgTFsq0CbvEqStCI8-tDVRHBZLQ3nWENln9gk3bGd0mnUuPVBK-xR6BvKVPrqStmgG9LYdl4wp8F7sVl4T7s7YncJUibBcx1JxDlefIUZqq3AAKWLbjkFwgWItkl2_FCjLWkzX-y4O-ieKgt7gHLhuKd-F6oovh4KUbF1SJp3-bjFc',
    ),
    const _GenreTileData(
      badgeText: 'Smooth',
      badgeTextColor: DundaColors.secondaryFixed,
      title: 'Late Night R&B',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFF312E81), // indigo-900
        DundaColors.surfaceContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCYrC5zbehIhn8RSMXZAbnEMmZiUl44E-_DuQ-Goc9X3kMlVnjkb026u8QYdyAgcTVEHjXhRE6GfskSP_DmozhnBbdx5xiGNSQIlDUKXjIkAPBRgHXa7gzGiIMtAd2OPEP8erkI60K9zeMmilheZ495R56k9NN-EbDJwQklbJ0utzBeriE7pXayvLVsfLF7C0dyHtYepmce5-Y2RxAzpLm5MynvGkDPp7LfmB7Rmx0',
    ),
    const _GenreTileData(
      badgeText: 'Radio Replay',
      badgeTextColor: DundaColors.secondary,
      trailingBadgeIcon: Icons.radio_outlined,
      title: 'Live FM Studio Tapes',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        Color(0xFF9A3412), // orange-800
        DundaColors.secondaryContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBWsS-cK--mIk4lQWgG1kIcG7triR35gseRmVdyVUpiTS7DPQ9rXMxqFHj1M9ftRlG_hZRXTNi-OKashpPtIMVG2As5j-zm74iBFlVvQI77tVp12sA8UOUPws0p3zveixZOsh0awtldRW7h5Br7xGvOVVG8zdRSSMH9hZsIOL9XT_BC0nNIoP0lcsJQiRu8zkCVl0BQG5NcSbAeDHgzHEqJ2De6_eveIDR0AbOlRcw',
    ),
    _GenreTileData(
      badgeText: 'Street Anthems',
      badgeTextColor: DundaColors.primary,
      title: 'Copperbelt Bama Yubu',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF065F46), // emerald-800
        DundaColors.primaryContainer.withValues(alpha: 0.60),
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBlqz8LOnVNxsC9qTj1E-RZ46ZQ4VHYVUEGvf4TodW-AR_xkTZtYiiPeIBnV8k6xfYpCjebf3wQ9wA1yJ3aZDXx93kY3wpaWEi5Rb2uJtLGruR8qCaZ9kj0kH3qxmPIhVHJwxWdeYFYJuKzXnfLIL3Qa6JPk26MtmXstwNsEIxSYEX18qyNBf33tpwSswFj1VGuLv3mUdBJCXYM5p5zC8aQeACdGbLA2mDi1QcICrA',
    ),
  ];

  final DundaStateController _appState = DundaStateController.instance;
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;
  bool _isAudioIdSpinning = false;
  Timer? _audioIdTimer;
  late final AnimationController _spinController;

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onGlobalStateChanged);
    _searchFocusNode.addListener(() {
      if (mounted) {
        setState(() {
          _isSearchFocused = _searchFocusNode.hasFocus;
        });
      }
    });
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _audioIdTimer?.cancel();
    _searchFocusNode.dispose();
    _spinController.dispose();
    super.dispose();
  }

  void _triggerAudioId() {
    if (_isAudioIdSpinning) return;
    setState(() => _isAudioIdSpinning = true);
    _spinController.repeat();

    _audioIdTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _spinController.stop();
      _spinController.reset();
      setState(() => _isAudioIdSpinning = false);
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: DundaColors.surfaceContainerHigh,
          title: Text(
            'Find That Song',
            style: DundaTypography.headlineMd(color: DundaColors.primary),
          ),
          content: Text(
            'Listening to music nearby...',
            style: DundaTypography.bodyMd(color: DundaColors.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: DundaTypography.labelMd(color: DundaColors.primary),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Content with Sticky Search Deck
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: topPadding + 64),
              child: CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: [
                  // 1. STICKY TOP SEARCH DECK
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickySearchDeckDelegate(
                      height: 112,
                      child: _buildStickySearchDeck(),
                    ),
                  ),

                  // Scrollable Body Sections
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: bottomPadding + 148),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // 2. TRENDING TAGS STRIP
                        _buildTrendingTagsStrip(),

                        // DATA-SAVER BANNER CHIP
                        _buildDataSaverBannerChip(),

                        // 3. LIVE REGIONAL CHARTS CAROUSEL
                        _buildLiveRegionalChartsSection(),

                        // 4. SEARCH BY PRODUCER / BEATMAKER STRIP
                        _buildFindByBeatmakerSection(),

                        // 5. BROWSE ALL GENRES & MOODS (2-COLUMN GRID)
                        _buildExploreGenresGridSection(),

                        // 6. CURATED DISCOVERY CALLOUT / COMMUNITY RADAR
                        _buildLocalFrequencyRadarSection(),
                      ]),
                    ),
                  ),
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
              child: Row(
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
                            color: DundaColors.primaryContainer,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Text(
                        'DUNDA',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.primaryContainer,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),

                  // Center Title: Explore
                  Expanded(
                    child: Center(
                      child: Text(
                        'Explore',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                  ),

                  // Right Actions: Offline Bolt + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ExploreHoverIconButton(
                        icon: Icons.offline_bolt_outlined,
                        size: 20,
                        defaultColor: DundaColors.onSurfaceVariant,
                        hoverColor: DundaColors.primary,
                        onTap: () {
                          Navigator.of(context)
                              .pushReplacementNamed('/library');
                        },
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context)
                              .pushReplacementNamed('/profile');
                        },
                        child: Container(
                          width: 32, // w-8
                          height: 32, // h-8
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E676)
                                    .withValues(alpha: 0.20),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.network(
                              _profileAvatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: DundaColors.surfaceContainerHigh,
                                child: const Icon(
                                  Icons.person,
                                  size: 18,
                                  color: DundaColors.primary,
                                ),
                              ),
                            ),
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

  Widget _buildStickySearchDeck() {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsets.only(
            left: 16, // px-gutter
            right: 16,
            top: 8, // pt-space-sm
            bottom: 12, // pb-space-md
          ),
          decoration: BoxDecoration(
            color: DundaColors.surface.withValues(alpha: 0.95),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.30),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Search Bar Form (h-12 = 48px)
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12), // px-space-md
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                  border: _isSearchFocused
                      ? Border.all(
                          color: DundaColors.primaryContainer,
                          width: 2,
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
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: DundaColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4), // mr-space-xs
                    Expanded(
                      child: TextField(
                        focusNode: _searchFocusNode,
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ),
                        cursorColor: DundaColors.primaryContainer,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText:
                              'Search songs, artists, producers, lyrics...',
                          hintStyle: DundaTypography.bodyMd(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4), // ml-space-xs
                    // Audio ID Button
                    _AudioIdMicButton(
                      spinController: _spinController,
                      onTap: _triggerAudioId,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    // Voice Search Button
                    _VoiceSearchCircleButton(
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              // Quick Search Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < _filterPills.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4), // gap-space-xs
                      _SearchFilterPill(
                        label: _filterPills[i],
                        isActive: i == 0,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingTagsStrip() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        top: 8, // pt-space-sm
        bottom: 4, // pb-space-xs
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4), // py-1
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 4), // pr-1
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 15,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 4), // gap-1
                  Text(
                    'HOT',
                    style: DundaTypography.labelSm(
                      color: DundaColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4), // gap-space-xs
            for (int i = 0; i < _trendingTags.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              _TrendingHashtagPill(tag: _trendingTags[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataSaverBannerChip() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16, // px-gutter
        vertical: 4, // my-space-xs
      ),
      child: Container(
        padding: const EdgeInsets.all(8), // p-space-sm
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.offline_bolt_outlined,
                    size: 18,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Lite Audio',
                            style: DundaTypography.bodySm(
                              color: DundaColors.primary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: ' available on all chart hits (<3MB)',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8, // px-2
                vertical: 2, // py-0.5
              ),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                'ACTIVE',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveRegionalChartsSection() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 12, // pt-space-md
        bottom: 8, // pb-space-sm
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 16, // px-gutter
              right: 16,
              bottom: 8, // mb-space-sm
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Top Charts',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, // px-2
                        vertical: 2, // py-0.5
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6, // w-1.5
                            height: 6, // h-1.5
                            decoration: const BoxDecoration(
                              color: DundaColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4), // gap-1
                          Text(
                            '20m ago',
                            style: DundaTypography.labelSm(
                              color: DundaColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'See all',
                  style: DundaTypography.labelMd(
                    color: DundaColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Swipeable Chart Cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(
              left: 16, // px-gutter
              right: 16,
              bottom: 4, // pb-space-xs
            ),
            child: Row(
              children: [
                // Chart Card 1: Top 20 Zambia
                _buildRegionalChartCard(
                  glowColor: DundaColors.primary.withValues(alpha: 0.10),
                  badgeText: '#1 ZED HEAT',
                  badgeBg: DundaColors.primaryContainer,
                  badgeFg: DundaColors.onPrimaryContainer,
                  title: 'Top 20 Zambia',
                  subtitle: 'Lusaka & National Airwaves',
                  playBtnBg: DundaColors.primaryContainer,
                  playBtnFg: DundaColors.onPrimaryContainer,
                  rank1Color: DundaColors.primary,
                  tracks: _top20ZambiaTracks,
                ),
                const SizedBox(width: 12), // gap-space-md

                // Chart Card 2: Campus Hits
                _buildRegionalChartCard(
                  glowColor:
                      DundaColors.secondaryContainer.withValues(alpha: 0.10),
                  badgeText: '#1 CAMPUS TRENDING',
                  badgeBg: DundaColors.secondary,
                  badgeFg: DundaColors.onSecondary,
                  title: 'Campus Hits',
                  subtitle: 'UNZA, CBU & Apex Top 10',
                  playBtnBg: DundaColors.secondaryContainer,
                  playBtnFg: DundaColors.onSecondary,
                  rank1Color: DundaColors.secondary,
                  tracks: _campusHitsTracks,
                ),
                const SizedBox(width: 12), // gap-space-md

                // Chart Card 3: Copperbelt Anthems
                _buildRegionalChartCard(
                  glowColor: DundaColors.primary.withValues(alpha: 0.10),
                  badgeText: 'HEAVY BASS',
                  badgeBg: DundaColors.surfaceContainerHighest,
                  badgeFg: DundaColors.primary,
                  title: 'Copperbelt Anthems',
                  subtitle: 'Ndola, Kitwe & Mufulira Bangerz',
                  playBtnBg: DundaColors.primaryContainer,
                  playBtnFg: DundaColors.onPrimaryContainer,
                  rank1Color: DundaColors.primary,
                  tracks: _copperbeltAnthemsTracks,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionalChartCard({
    required Color glowColor,
    required String badgeText,
    required Color badgeBg,
    required Color badgeFg,
    required String title,
    required String subtitle,
    required Color playBtnBg,
    required Color playBtnFg,
    required Color rank1Color,
    required List<_ChartTrackData> tracks,
  }) {
    return Container(
      width: 290, // w-[290px]
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Top-right ambient orb (-right-8 -top-8 w-28 h-28 blur-2xl)
          Positioned(
            right: -32,
            top: -32,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 112,
                height: 112,
                color: glowColor,
                blurSigma: 32,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12), // p-space-md
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 4), // mb-1
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // px-2
                              vertical: 2, // py-0.5
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              badgeText,
                              style: DundaTypography.labelSm(
                                color: badgeFg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            title,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {
                        Navigator.of(context).pushNamed('/player');
                      },
                      child: Container(
                        width: 36, // w-9
                        height: 36, // h-9
                        decoration: BoxDecoration(
                          color: playBtnBg,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: playBtnFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12), // mb-space-sm + pt-space-xs

                // 3 Track Rows
                for (int i = 0; i < tracks.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8), // space-y-space-sm
                  _buildChartTrackRow(
                    track: tracks[i],
                    isFirstRank: i == 0,
                    rank1Color: rank1Color,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartTrackRow({
    required _ChartTrackData track,
    required bool isFirstRank,
    required Color rank1Color,
  }) {
    Widget deltaWidget;
    if (track.rankDelta == null) {
      deltaWidget = Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Text(
          '━',
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ).copyWith(fontSize: 12),
        ),
      );
    } else {
      final isUp = track.rankDelta! > 0;
      final deltaColor = isUp ? DundaColors.primary : DundaColors.error;
      deltaWidget = Padding(
        padding: EdgeInsets.only(
          left: track.extraSubLabel != null ? 4 : 0,
          right: track.extraSubLabel == null ? 4 : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUp
                      ? Icons.arrow_drop_up_rounded
                      : Icons.arrow_drop_down_rounded,
                  size: 15,
                  color: deltaColor,
                ),
                Text(
                  '${track.rankDelta!.abs()}',
                  style: DundaTypography.labelSm(
                    color: deltaColor,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 11),
                ),
              ],
            ),
            if (track.extraSubLabel != null)
              Text(
                track.extraSubLabel!,
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(fontSize: 9),
              ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4), // p-space-xs
      decoration: BoxDecoration(
        color: isFirstRank
            ? DundaColors.surfaceContainerHigh.withValues(alpha: 0.60)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8), // rounded-lg
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20, // w-5
            child: Text(
              '${track.rank}',
              textAlign: TextAlign.center,
              style: DundaTypography.headlineMd(
                color: isFirstRank ? rank1Color : DundaColors.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8), // gap-space-sm
          Container(
            width: 40, // w-10
            height: 40, // h-10
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              track.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.music_note_rounded,
                color: DundaColors.primary,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 8), // gap-space-sm
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          deltaWidget,
        ],
      ),
    );
  }

  Widget _buildFindByBeatmakerSection() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 12, // pt-space-md
        bottom: 8, // pb-space-sm
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 16, // px-gutter
              right: 16,
              bottom: 8, // mb-space-sm
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find by Beatmaker',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'The minds behind the Zambian signature sound',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Explore',
                  style: DundaTypography.labelMd(
                    color: DundaColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(
              left: 16, // px-gutter
              right: 16,
              bottom: 4, // pb-space-xs
            ),
            child: Row(
              children: [
                for (int i = 0; i < _beatmakers.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8), // gap-space-sm
                  _BeatmakerCard(beatmaker: _beatmakers[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreGenresGridSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        top: 12, // pt-space-md
        bottom: 16, // pb-space-lg
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore Genres & Vibes',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Tap to dive',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // mb-space-sm

          // 2-Column Grid of 8 Tactile Genre Tiles
          for (int row = 0; row < 4; row++) ...[
            if (row > 0) const SizedBox(height: 8), // gap-space-sm
            Row(
              children: [
                Expanded(
                  child: _GenreVibeTile(tile: _genreTiles[row * 2]),
                ),
                const SizedBox(width: 8), // gap-space-sm
                Expanded(
                  child: _GenreVibeTile(tile: _genreTiles[row * 2 + 1]),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocalFrequencyRadarSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        bottom: 24, // pb-space-xl
      ),
      child: Container(
        padding: const EdgeInsets.all(12), // p-space-md
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8), // pr-space-sm
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.cell_tower_rounded,
                          size: 18,
                          color: DundaColors.primary,
                        ),
                        const SizedBox(width: 4), // gap-space-xs
                        Text(
                          'NEARBY RADIO & HANGOUTS',
                          style: DundaTypography.labelSm(
                            color: DundaColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4), // mb-1
                    Text(
                      "What's playing in Kabwata?",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'See what people are listening to near you',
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
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () {
                Navigator.of(context).pushNamed('/studio');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-space-md
                  vertical: 8, // py-2
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  'Tune In',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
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
                          widthFactor: 0.40, // w-2/5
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
                                padding: const EdgeInsets.only(left: 4),
                                child: Row(
                                  children: [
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
                                    const SizedBox(width: 8),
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
                                              const SizedBox(width: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: DundaColors
                                                      .surfaceContainerLowest,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  'HQ',
                                                  style:
                                                      DundaTypography.labelSm(
                                                    color: DundaColors.primary,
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

                          // Right Controls
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _ExploreHoverIconButton(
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
                                const SizedBox(width: 4),
                                PressableScaleButton(
                                  pressedScale: 0.95,
                                  onTap: () {
                                    _appState.togglePlayPause();
                                  },
                                  child: Container(
                                    width: 44,
                                    height: 44,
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
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ExploreBottomNavTab(
                    icon: Icons.radio_outlined,
                    label: 'Home',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                    },
                  ),
                  _ExploreBottomNavTab(
                    icon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    isActive: true,
                    onTap: () {},
                  ),
                  _ExploreBottomNavTab(
                    icon: Icons.waves_rounded,
                    label: 'Library',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/library');
                    },
                  ),
                  _ExploreBottomNavTab(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Profile',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/profile');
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

class _StickySearchDeckDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  const _StickySearchDeckDelegate({
    required this.height,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _StickySearchDeckDelegate oldDelegate) => true;
}

class _AudioIdMicButton extends StatefulWidget {
  final AnimationController spinController;
  final VoidCallback onTap;

  const _AudioIdMicButton({
    required this.spinController,
    required this.onTap,
  });

  @override
  State<_AudioIdMicButton> createState() => _AudioIdMicButtonState();
}

class _AudioIdMicButtonState extends State<_AudioIdMicButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: widget.onTap,
        child: SizedBox(
          width: 32, // w-8
          height: 32, // h-8
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _isHovered
                      ? DundaColors.primaryContainer
                      : DundaColors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: RotationTransition(
                  turns: widget.spinController,
                  child: Icon(
                    Icons.graphic_eq_rounded,
                    size: 18,
                    color: _isHovered
                        ? DundaColors.onPrimaryContainer
                        : DundaColors.primaryContainer,
                  ),
                ),
              ),
              const Positioned(
                top: -2, // -top-0.5
                right: -2, // -right-0.5
                child: PingDot(
                  size: 8, // w-2 h-2
                  color: DundaColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceSearchCircleButton extends StatefulWidget {
  final VoidCallback onTap;

  const _VoiceSearchCircleButton({required this.onTap});

  @override
  State<_VoiceSearchCircleButton> createState() =>
      _VoiceSearchCircleButtonState();
}

class _VoiceSearchCircleButtonState extends State<_VoiceSearchCircleButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: widget.onTap,
        child: Container(
          width: 32, // w-8
          height: 32, // h-8
          decoration: const BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.mic_rounded,
            size: 18,
            color: _isHovered
                ? DundaColors.onSurface
                : DundaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SearchFilterPill extends StatefulWidget {
  final String label;
  final bool isActive;

  const _SearchFilterPill({
    required this.label,
    required this.isActive,
  });

  @override
  State<_SearchFilterPill> createState() => _SearchFilterPillState();
}

class _SearchFilterPillState extends State<_SearchFilterPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12, // px-space-md
            vertical: 6, // py-1.5
          ),
          decoration: BoxDecoration(
            color: widget.isActive
                ? DundaColors.primaryContainer
                : DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: widget.isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            widget.label,
            style: DundaTypography.labelMd(
              color: widget.isActive
                  ? DundaColors.onPrimaryContainer
                  : (_isHovered
                      ? DundaColors.onSurface
                      : DundaColors.onSurfaceVariant),
              fontWeight:
                  widget.isActive ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendingHashtagPill extends StatefulWidget {
  final String tag;

  const _TrendingHashtagPill({required this.tag});

  @override
  State<_TrendingHashtagPill> createState() => _TrendingHashtagPillState();
}

class _TrendingHashtagPillState extends State<_TrendingHashtagPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: 8, // px-space-sm
          vertical: 4, // py-1
        ),
        decoration: BoxDecoration(
          color: _isHovered
              ? DundaColors.surfaceContainer
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          widget.tag,
          style: DundaTypography.bodySm(
            color: DundaColors.onSurfaceVariant,
          ).copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _BeatmakerCard extends StatefulWidget {
  final _BeatmakerData beatmaker;

  const _BeatmakerCard({required this.beatmaker});

  @override
  State<_BeatmakerCard> createState() => _BeatmakerCardState();
}

class _BeatmakerCardState extends State<_BeatmakerCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final b = widget.beatmaker;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 96, // w-24
        padding: const EdgeInsets.all(4), // p-space-xs
        decoration: BoxDecoration(
          color: _isHovered
              ? DundaColors.surfaceContainer
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12), // rounded-xl
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 64, // w-16
              height: 64, // h-16
              child: Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AnimatedScale(
                      scale: _isHovered ? 1.05 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Image.network(
                        b.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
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
                      decoration: BoxDecoration(
                        color: b.badgeBg,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        b.badgeIcon,
                        size: 12,
                        color: b.badgeFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4), // mb-space-xs
            Text(
              b.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DundaTypography.labelMd(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              b.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreVibeTile extends StatefulWidget {
  final _GenreTileData tile;

  const _GenreVibeTile({required this.tile});

  @override
  State<_GenreVibeTile> createState() => _GenreVibeTileState();
}

class _GenreVibeTileState extends State<_GenreVibeTile> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tile;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 112, // h-28
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), // rounded-xl
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.gradientColors,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Overlapping rotated artwork corner (-right-3 -bottom-3 w-16 h-16)
                Positioned(
                  right: -12,
                  bottom: -12,
                  child: AnimatedRotation(
                    turns: (_isHovered ? 6 : 12) / 360.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 64, // w-16
                      height: 64, // h-16
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8), // rounded-lg
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        t.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: DundaColors.surfaceContainerLowest,
                          child: const Icon(
                            Icons.music_note_rounded,
                            color: DundaColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Top-left Badge & Title (p-space-sm = 8px)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6, // px-1.5
                              vertical: 2, // py-0.5
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceContainerLowest
                                  .withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              t.badgeText.toUpperCase(),
                              style: DundaTypography.labelSm(
                                color: t.badgeTextColor,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9),
                            ),
                          ),
                          if (t.trailingBadgeIcon != null) ...[
                            const SizedBox(width: 4), // gap-1
                            Icon(
                              t.trailingBadgeIcon,
                              size: 14,
                              color: DundaColors.secondary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4), // mt-1
                      Text(
                        t.title,
                        style: DundaTypography.titleSm(
                          color: t.titleColor,
                          fontWeight: FontWeight.w700,
                        ).copyWith(height: 1.25),
                      ),
                    ],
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

class _ExploreHoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color defaultColor;
  final Color hoverColor;
  final VoidCallback onTap;

  const _ExploreHoverIconButton({
    required this.icon,
    required this.size,
    required this.defaultColor,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  State<_ExploreHoverIconButton> createState() =>
      _ExploreHoverIconButtonState();
}

class _ExploreHoverIconButtonState extends State<_ExploreHoverIconButton> {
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

class _ExploreBottomNavTab extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ExploreBottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_ExploreBottomNavTab> createState() => _ExploreBottomNavTabState();
}

class _ExploreBottomNavTabState extends State<_ExploreBottomNavTab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isActive
        ? DundaColors.primaryContainer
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
              Icon(
                widget.icon,
                size: 24,
                color: color,
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                style: DundaTypography.labelSm(
                  color: color,
                  fontWeight:
                      widget.isActive ? FontWeight.w600 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
