import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/audio_listener_service.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';
import 'album_detail_screen.dart';
import 'creator_catalog_screen.dart';

class DundaExploreScreen extends StatefulWidget {
  final bool autoFocusSearch;

  const DundaExploreScreen({
    super.key,
    this.autoFocusSearch = false,
  });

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
  final IconData? trailingBadgeIcon;
  final String title;
  final Color titleColor;
  final List<Color> gradientColors;
  final String imageUrl;

  const _GenreTileData({
    required this.badgeText,
    this.trailingBadgeIcon,
    required this.title,
    required this.titleColor,
    required this.gradientColors,
    required this.imageUrl,
  });
}

class _DundaExploreScreenState extends State<DundaExploreScreen>
    with SingleTickerProviderStateMixin {
  bool _chartsExpanded = false;
  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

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
    _ChartTrackData(
      rank: 4,
      title: 'Never Fold',
      artist: 'Slapdee',
      rankDelta: 2,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
    ),
    _ChartTrackData(
      rank: 5,
      title: 'Amalango',
      artist: 'Towela Kaira',
      rankDelta: 1,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyuYOavrAo2i6k2apxkCgceguCBNYdXfC8FODEmuZ9aBTun8uqua7OrYqxeUb99UPC9imYIstt2JGftP4WpONLFejw-79ThoK_buNY4mb4y8vhvDZZw0SXK-u32_jGKS7bTpqcZLWGiUI_b0liJT1AmKhGmGximygGjwtDvHUBpOZQ0_k8Y7KkLluxtJnZFWTNYc2fz9Gc3E17M2qXBTRCs-3gdeldeibCAI0QY_k',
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
    _ChartTrackData(
      rank: 4,
      title: 'Aweah',
      artist: 'Yo Maps',
      rankDelta: 1,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
    ),
    _ChartTrackData(
      rank: 5,
      title: 'Ba Yubu',
      artist: 'Chef 187',
      rankDelta: null,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCc8AKQlp_mKI4n-HewPQWU6xPwxrES0AKpf48DI_DnAhiJ1eJOAEztiSEwa8MKghGKnqc38YVsijvLycE2MIDektLm_7NPVkse-cRmlnnBRgREwPOYoYFHb4Grk2tEMgpCTtouGrqhxOGo6a8sP77F-l2SNs_Vaz3VTq_k-wzmu7sawfcF26WFxTMnAPin1nvRDi8nyqqWL8Fixtr9v0zq904t_lxuN__0qCfxLY0',
    ),
  ];

  static const List<_ChartTrackData> _copperbeltAnthemsTracks = [
    _ChartTrackData(
      rank: 1,
      title: 'Night Shift',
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
    _ChartTrackData(
      rank: 4,
      title: 'Fwedede',
      artist: 'Dizmo ft. Jae Cash',
      rankDelta: 2,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
    ),
    _ChartTrackData(
      rank: 5,
      title: 'Blessings',
      artist: 'Pompi',
      rankDelta: null,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDsRvbNS9s9i8hwny8FW7BBv8r3RgPb5lLVQpqILc2WbuHJZnH-mex6rwOWIpfq3g2srDkPbYMFrZt-fbDvMAiHQH8mi0wGm-V5a_gJHy36MKDWu7SCPPdQ5dF-aZfkgCVZIwvD6nxa91K9EYsFf8ME9shI5oPRG7ZrpWvWnmHVI1tYp0W1WbygCXlGLUcZLzdrWa1VnL5UvlySVbfOMoVn64Q_u7bLmUjgxoN2GJU',
    ),
  ];

  static final List<_BeatmakerData> _beatmakers = [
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
      subtitle: 'Amapiano Grooves',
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
      title: 'Afrobeats & Kalindula',
      titleColor: DundaColors.onPrimaryContainer,
      gradientColors: [
        const Color(0xFF047857), // emerald-700
        DundaColors.primaryContainer.withValues(alpha: 0.80),
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuD4fldyF9L3abWj2Q6R3WEylT2WDwYpdK-3caIR3tGiyCDtOL_l8Rv50UAibOoiH0VfRWM7p8gTMMNWeYrLUDBpDP_21P_u4WtHcOJH5N1gaAG_58a2_vZZr448PFUq0IyyWLIbMWER3Rj_SIIiN9wv5ONts4T61_1Vyt4Hbym62sk73bbrRTpmXEa8hSsuqhWQrL-I1mHIppo0KecVo8vDdpNMKXOuEUXloMQVrAg',
    ),
    _GenreTileData(
      badgeText: 'Continental',
      title: 'Afrobeats & Pan-African',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFFD97706), // amber-600
        DundaColors.secondaryContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCY7XV_JgjtL3Z-mCHKCEOgvugXvlreLAF5lspx8JSfsCcepy_bcSjidOIBOlZTaggO0TavQF1ZQNPKNL-4ly99TAV_K7NX80dxQ1qTfT0EHapgiYScCtjBiVdMACzogrFyFeI9w-tLrZY9WuczDa2xjDe3K1lvvAQP60K4DSi8KF660TwGORJISK4B2iHNv5xqYZI8agMewneQA3qiYkbORft9DTsZSMMzlT8c36w',
    ),
    _GenreTileData(
      badgeText: 'Log Drum',
      title: 'Amapiano Groove',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF6B21A8), // purple-800
        DundaColors.surfaceContainerHigh,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB4tzLOX3sFJ5jjhHXz-uIn3zklGHJ7_QbPsPtQZXIFon7NF7nnESoh4l7KFQnFk5Wf72NGm8DlLGNphD6mrVkytD_VmiAjeIobZ1HkhhWXggTOr6e0YKXEnlLUXHaxsXEiNg6jlSJai8Z-DDYgeae_qC6yWxWaF1JFm1mTV-6dCS3iTTgHlczLaF5Eze2wpi4tDQe3y5xZETb3KWrUPM_7htO9a11ac2PHbQ9nvnU',
    ),
    _GenreTileData(
      badgeText: 'Bars & Rhymes',
      title: 'Hip-Hop & Drill',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF991B1B), // red-800
        DundaColors.surfaceContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCLYK0An70lVeBH2XCkOyVe0ePhAiU9tD0f2w0jNNw9aX4JxXyuWXsWXDB-K0D8VOc3LLmAgF4sNPKUjC4nPu18BuZAkboGya-CgkKgel6OfMKF_IfDLUKUjQUVOAgZt1m7JZ0OlQ7GNBHodNWgyj8bnjy_ALMOX8Dm8XOwQ45GGGaNIJF7VHgphQgesh33PyIk32qc-Ml3JhsEGIik-3YK9zRYh7q0GwDWFSX0Mj8',
    ),
    _GenreTileData(
      badgeText: 'Inspiration',
      title: 'Gospel & Soul Uplift',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF0F766E), // teal-700
        DundaColors.surfaceContainerHigh,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyIy8RxHTUuyRxjw87MceXj7QZJ2WwpwEgWUg0uVlfVvkFuFU2Da6wV4T7xYgTFsq0CbvEqStCI8-tDVRHBZLQ3nWENln9gk3bGd0mnUuPVBK-xR6BvKVPrqStmgG9LYdl4wp8F7sVl4T7s7YncJUibBcx1JxDlefIUZqq3AAKWLbjkFwgWItkl2_FCjLWkzX-y4O-ieKgt7gHLhuKd-F6oovh4KUbF1SJp3-bjFc',
    ),
    _GenreTileData(
      badgeText: 'Smooth',
      title: 'Late Night R&B',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF312E81), // indigo-900
        DundaColors.surfaceContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCYrC5zbehIhn8RSMXZAbnEMmZiUl44E-_DuQ-Goc9X3kMlVnjkb026u8QYdyAgcTVEHjXhRE6GfskSP_DmozhnBbdx5xiGNSQIlDUKXjIkAPBRgHXa7gzGiIMtAd2OPEP8erkI60K9zeMmilheZ495R56k9NN-EbDJwQklbJ0utzBeriE7pXayvLVsfLF7C0dyHtYepmce5-Y2RxAzpLm5MynvGkDPp7LfmB7Rmx0',
    ),
    _GenreTileData(
      badgeText: 'Radio Replay',
      trailingBadgeIcon: Icons.radio_outlined,
      title: 'Live FM Studio Tapes',
      titleColor: DundaColors.onSurface,
      gradientColors: [
        const Color(0xFF9A3412), // orange-800
        DundaColors.secondaryContainer,
        DundaColors.surfaceContainerLowest,
      ],
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBWsS-cK--mIk4lQWgG1kIcG7triR35gseRmVdyVUpiTS7DPQ9rXMxqFHj1M9ftRlG_hZRXTNi-OKashpPtIMVG2As5j-zm74iBFlVvQI77tVp12sA8UOUPws0p3zveixZOsh0awtldRW7h5Br7xGvOVVG8zdRSSMH9hZsIOL9XT_BC0nNIoP0lcsJQiRu8zkCVl0BQG5NcSbAeDHgzHEqJ2De6_eveIDR0AbOlRcw',
    ),
    _GenreTileData(
      badgeText: 'Street Anthems',
      title: 'Street Bama Yubu',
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
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchFocused = false;
  bool _isAudioIdSpinning = false;
  bool _isSearchingRemote = false;
  bool _didHandleRouteArgs = false;
  String _searchQuery = '';
  int _selectedSearchFilterIndex = 0;
  Timer? _audioIdTimer;
  Timer? _liveSearchDebounce;
  late final AnimationController _spinController;

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  void _scheduleLiveRemoteSearch(String query) {
    _liveSearchDebounce?.cancel();
    if (query.length < 2) {
      if (_isSearchingRemote && mounted) {
        setState(() => _isSearchingRemote = false);
      }
      return;
    }
    _liveSearchDebounce = Timer(const Duration(milliseconds: 280), () async {
      if (!mounted || _searchQuery != query) return;
      setState(() => _isSearchingRemote = true);
      try {
        await _appState.loadSpotifyTracks(query: query);
      } finally {
        if (mounted && _searchQuery == query) {
          setState(() => _isSearchingRemote = false);
        }
      }
    });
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
    _searchController.addListener(() {
      if (!mounted) return;
      final next = _searchController.text.trim();
      if (next != _searchQuery) {
        setState(() => _searchQuery = next);
        _scheduleLiveRemoteSearch(next);
      }
    });
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    if (widget.autoFocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didHandleRouteArgs) {
      _didHandleRouteArgs = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['focusSearch'] == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _searchFocusNode.requestFocus();
        });
      }
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _audioIdTimer?.cancel();
    _liveSearchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _spinController.dispose();
    super.dispose();
  }

  void _triggerAudioId() {
    if (_isAudioIdSpinning) return;
    setState(() => _isAudioIdSpinning = true);
    _spinController.repeat();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _SongRecognitionSheet(),
    ).whenComplete(() {
      AudioListenerService.instance.cancelListening();
      if (!mounted) return;
      _spinController.stop();
      _spinController.reset();
      setState(() => _isAudioIdSpinning = false);
    });
  }

  void _openVoiceSearchSheet() {
    final p = DundaPalette.of(context);
    const voicePresets = <String>[
      'Yo Maps',
      'Ba Yubu',
      'DJ Mzenga',
      'Amapiano Groove',
      'Gospel',
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DundaColors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: DundaColors.primary.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: DundaColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Voice Search Ready',
                            style: DundaTypography.titleSm(color: p.onSurface),
                          ),
                          Text(
                            'Tap a spoken prompt or say an artist, song, or mood',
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final phrase in voicePresets)
                      ActionChip(
                        avatar: const Icon(
                          Icons.graphic_eq_rounded,
                          size: 16,
                          color: DundaColors.primary,
                        ),
                        label: Text(phrase),
                        backgroundColor: p.card,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          _searchController.text = phrase;
                          _searchController.selection = TextSelection.collapsed(
                            offset: phrase.length,
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveSearchResultsSection() {
    final p = DundaPalette.of(context);
    final q = _searchQuery.toLowerCase();
    const filterLabels = ['All', 'Songs', 'Artists', 'Beatmakers', 'Genres'];

    final trackMatches = [
      for (final track in _appState.allTracks)
        if (track.title.toLowerCase().contains(q) ||
            track.artist.toLowerCase().contains(q) ||
            track.genreStationSubtitle.toLowerCase().contains(q))
          track,
    ];
    final allChartTracks = [
      ..._top20ZambiaTracks,
      ..._campusHitsTracks,
      ..._copperbeltAnthemsTracks,
    ];
    final seenChartTitles = <String>{
      for (final t in trackMatches) t.title.toLowerCase(),
    };
    final chartMatches = <_ChartTrackData>[];
    for (final item in allChartTracks) {
      final key = item.title.toLowerCase();
      if ((key.contains(q) || item.artist.toLowerCase().contains(q)) &&
          seenChartTitles.add(key)) {
        chartMatches.add(item);
      }
    }
    final albumMatches = [
      for (final album in DundaAlbumData.catalog)
        if (album.title.toLowerCase().contains(q) ||
            album.artist.toLowerCase().contains(q))
          album,
    ];
    final beatmakerMatches = [
      for (final bm in _beatmakers)
        if (bm.name.toLowerCase().contains(q) ||
            bm.subtitle.toLowerCase().contains(q))
          bm,
    ];
    final genreMatches = [
      for (final g in _genreTiles)
        if (g.title.toLowerCase().contains(q) ||
            g.badgeText.toLowerCase().contains(q))
          g,
    ];

    final showSongs =
        _selectedSearchFilterIndex == 0 ||
        _selectedSearchFilterIndex == 1 ||
        _selectedSearchFilterIndex == 2;
    final showBeatmakers =
        _selectedSearchFilterIndex == 0 || _selectedSearchFilterIndex == 3;
    final showGenres =
        _selectedSearchFilterIndex == 0 || _selectedSearchFilterIndex == 4;

    final hasResults =
        (showSongs &&
            (trackMatches.isNotEmpty ||
                chartMatches.isNotEmpty ||
                albumMatches.isNotEmpty)) ||
        (showBeatmakers && beatmakerMatches.isNotEmpty) ||
        (showGenres && genreMatches.isNotEmpty);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < filterLabels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _SearchFilterPill(
                    label: filterLabels[i],
                    isActive: _selectedSearchFilterIndex == i,
                    onTap: () =>
                        setState(() => _selectedSearchFilterIndex = i),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_isSearchingRemote)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: DundaColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Searching live catalog...',
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          if (!hasResults)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 32,
                    color: p.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No matches for "$_searchQuery"',
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try searching another artist, track title, beatmaker, or clear filters.',
                    textAlign: TextAlign.center,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                ],
              ),
            )
          else ...[
            if (showSongs &&
                (trackMatches.isNotEmpty || chartMatches.isNotEmpty)) ...[
              Text(
                'TRACKS & ARTISTS',
                style: DundaTypography.labelSm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              for (final track in trackMatches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: DundaNetworkImage(
                        url: track.artworkUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  subtitle: Text(
                    '${track.artist} • ${track.genreStationSubtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  trailing: const Icon(
                    Icons.play_arrow_rounded,
                    color: DundaColors.primary,
                  ),
                  onTap: () => _appState.selectTrackById(track.id),
                ),
            ],
            if (showSongs && chartMatches.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final item in chartMatches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: DundaNetworkImage(
                        url: item.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  subtitle: Text(
                    '${item.artist} • Top 20 Chart #${item.rank}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  trailing: Icon(
                    Icons.open_in_new_rounded,
                    color: DundaColors.secondary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaAlbumDetailScreen(
                          album: DundaAlbumData.forRelease(
                            title: item.title,
                            artist: item.artist,
                            imageUrl: item.imageUrl,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
            if (showSongs && albumMatches.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'ALBUMS',
                style: DundaTypography.labelSm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              for (final album in albumMatches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: DundaNetworkImage(
                        url: album.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(
                    album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  subtitle: Text(
                    '${album.artist} • Album',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: p.onSurfaceVariant,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaAlbumDetailScreen(album: album),
                      ),
                    );
                  },
                ),
            ],
            if (showBeatmakers && beatmakerMatches.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'BEATMAKERS',
                style: DundaTypography.labelSm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              for (final bm in beatmakerMatches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipOval(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: DundaNetworkImage(
                        url: bm.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(
                    bm.name,
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  subtitle: Text(
                    bm.subtitle,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaCreatorCatalogScreen(
                          title: '${bm.name} • Studio Catalog',
                          subtitle: bm.subtitle,
                          entries: [
                            for (final t in _top20ZambiaTracks.take(4))
                              DundaCatalogEntry(
                                title: t.title,
                                subtitle: t.artist,
                                imageUrl: t.imageUrl,
                                category: 'Produced',
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
            if (showGenres && genreMatches.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'GENRES & MOODS',
                style: DundaTypography.labelSm(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              for (final g in genreMatches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: DundaNetworkImage(
                        url: g.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  title: Text(
                    g.title,
                    style: DundaTypography.titleSm(color: p.onSurface),
                  ),
                  subtitle: Text(
                    g.badgeText,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaCreatorCatalogScreen(
                          title: g.title,
                          subtitle: '${g.badgeText} Curated Picks',
                          entries: [
                            for (final t in _top20ZambiaTracks.take(5))
                              DundaCatalogEntry(
                                title: t.title,
                                subtitle: t.artist,
                                imageUrl: t.imageUrl,
                                category: g.badgeText,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: p.surface,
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
                      height: 68,
                      child: _buildStickySearchDeck(),
                    ),
                  ),

                  // Scrollable Body Sections
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: bottomPadding + 148),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(
                        _searchQuery.isNotEmpty
                            ? [_buildLiveSearchResultsSection()]
                            : [
                                // 2. LIVE REGIONAL CHARTS CAROUSEL
                                _buildLiveRegionalChartsSection(),

                                // 3. SEARCH BY PRODUCER / BEATMAKER STRIP
                                _buildFindByBeatmakerSection(),

                                // 4. BROWSE ALL GENRES & MOODS (2-COLUMN GRID)
                                _buildExploreGenresGridSection(),
                              ],
                      ),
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
    final p = DundaPalette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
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
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Center Title: Explore
                  Center(
                    child: Text(
                      'Explore',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: p.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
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
                            child: DundaNetworkImage(
                              url: _dundaLogoUrl,
                              fit: BoxFit.contain,
                              errorWidget: Icon(
                                Icons.graphic_eq_rounded,
                                color: p.accent,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8), // gap-space-sm
                          Text(
                            'DUNDA',
                            style: DundaTypography.headlineMd(
                              color: p.accent,
                            ).copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),

                      // Spacer to keep centered header balanced (profile logo lives only in Library)
                      const SizedBox(width: 36, height: 36),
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
    final p = DundaPalette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.only(
            left: 16, // px-gutter
            right: 16,
            top: 8, // pt-space-sm
            bottom: 12, // pb-space-md
          ),
          decoration: BoxDecoration(
            color: p.glassSurface,
            boxShadow: p.cardShadow,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Search Bar Form (h-12 = 48px)
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 48,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12), // px-space-md
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(9999),
                  border: _isSearchFocused
                      ? Border.all(
                          color: DundaColors.secondary,
                          width: 1.5,
                        )
                      : null,
                  boxShadow: DundaElevation.cardLow,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: DundaColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4), // mr-space-xs
                    Expanded(
                      child: TextField(
                        key: const Key('explore_search_input'),
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        autofocus: widget.autoFocusSearch,
                        textInputAction: TextInputAction.search,
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ),
                        cursorColor: DundaColors.secondary,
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
                    if (_searchQuery.isNotEmpty) ...[
                      GestureDetector(
                        onTap: _searchController.clear,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 4), // ml-space-xs
                    // Audio ID Button
                    _AudioIdMicButton(
                      spinController: _spinController,
                      onTap: _triggerAudioId,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    // Voice Search Button
                    _VoiceSearchCircleButton(
                      onTap: _openVoiceSearchSheet,
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: DundaColors.secondary,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                          color: DundaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6, // w-1.5
                              height: 6, // h-1.5
                              decoration: BoxDecoration(
                                color: DundaColors.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4), // gap-1
                            Text(
                              '20m ago',
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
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
                    setState(() => _chartsExpanded = !_chartsExpanded);
                  },
                  child: Text(
                    _chartsExpanded ? 'Show Less' : 'Show More',
                    style: DundaTypography.labelMd(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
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
                // Chart Card 1: Top 20 Global
                _buildRegionalChartCard(
                  glowColor: DundaColors.primary.withValues(alpha: 0.10),
                  badgeText: '#1 GLOBAL HEAT',
                  badgeBg: DundaColors.primaryContainer,
                  badgeFg: DundaColors.secondary,
                  title: 'Top 20 Global',
                  subtitle: 'Top Global Radio Hits',
                  playBtnBg: DundaColors.primaryContainer,
                  playBtnFg: DundaColors.secondary,
                  rank1Color: DundaColors.secondary,
                  tracks: _top20ZambiaTracks,
                ),
                const SizedBox(width: 12), // gap-space-md

                // Chart Card 2: Campus Hits
                _buildRegionalChartCard(
                  glowColor:
                      DundaColors.secondaryContainer.withValues(alpha: 0.10),
                  badgeText: '#1 CAMPUS TRENDING',
                  badgeBg: DundaColors.secondary,
                  badgeFg: DundaColors.primary,
                  title: 'Campus Hits',
                  subtitle: 'Student Favorites Top 10',
                  playBtnBg: DundaColors.secondaryContainer,
                  playBtnFg: DundaColors.primary,
                  rank1Color: DundaColors.secondary,
                  tracks: _campusHitsTracks,
                ),
                const SizedBox(width: 12), // gap-space-md

                // Chart Card 3: Copperbelt Anthems
                _buildRegionalChartCard(
                  glowColor: DundaColors.primary.withValues(alpha: 0.10),
                  badgeText: 'HEAVY BASS',
                  badgeBg: DundaColors.primaryContainer,
                  badgeFg: DundaColors.secondary,
                  title: 'Heavy Bass Anthems',
                  subtitle: 'Non-Stop Street Hits',
                  playBtnBg: DundaColors.primaryContainer,
                  playBtnFg: DundaColors.secondary,
                  rank1Color: DundaColors.secondary,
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

                // Chart Track Rows (3 by default, up to 5 when expanded)
                for (int i = 0;
                    i < math.min(tracks.length, _chartsExpanded ? 5 : 3);
                    i++) ...[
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
      final deltaColor = isUp ? DundaColors.secondary : DundaColors.error;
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
          AddToLibraryIcon(
            isInLibrary: _appState.isSongInLibrary(track.title),
            onAdd: () => _appState.addSongToLibrary(track.title),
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
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: DundaColors.secondary,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                              'The minds behind the signature sound',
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
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaCreatorCatalogScreen(
                          title: 'Producers & Beatmakers',
                          subtitle: 'The minds behind the signature sound',
                          entries: [
                            for (final t in _top20ZambiaTracks)
                              DundaCatalogEntry(
                                title: t.title,
                                subtitle: t.artist,
                                imageUrl: t.imageUrl,
                                category: 'Charts',
                              ),
                          ],
                          creators: [
                            for (final b in _beatmakers)
                              DundaCreatorCatalogEntry(
                                name: b.name,
                                role: b.subtitle,
                                creditsLabel: 'Studio Producer',
                                imageUrl: b.imageUrl,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'Explore',
                    style: DundaTypography.labelMd(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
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
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      decoration: BoxDecoration(
                        color: DundaColors.secondary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Explore Genres & Vibes',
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
                  ],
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

  Widget _buildFloatingMiniPlayer() {
    return const DundaMiniPlayer(
      useShortTitle: true,
      padding: EdgeInsets.only(left: 16, right: 16, bottom: 6),
    );
  }

  Widget _buildBottomNavigationBar(double bottomPadding) {
    return DundaBottomNavBar(
      activeTab: 'explore',
      bottomPadding: bottomPadding,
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
          decoration: BoxDecoration(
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
  final VoidCallback? onTap;

  const _SearchFilterPill({
    required this.label,
    required this.isActive,
    this.onTap,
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
        onTap: widget.onTap ?? () {},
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
              fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w600,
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
              boxShadow: DundaElevation.cardLow,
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
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9),
                            ),
                          ),
                          if (t.trailingBadgeIcon != null) ...[
                            const SizedBox(width: 4), // gap-1
                            Icon(
                              t.trailingBadgeIcon,
                              size: 14,
                              color: DundaColors.onSurface,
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

class _SongRecognitionSheet extends StatefulWidget {
  const _SongRecognitionSheet();

  @override
  State<_SongRecognitionSheet> createState() => _SongRecognitionSheetState();
}

class _SongRecognitionSheetState extends State<_SongRecognitionSheet> {
  final DundaStateController _appState = DundaStateController.instance;
  final AudioListenerService _listener = AudioListenerService.instance;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
    _listener.addListener(_onStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _listener.startListening();
      }
    });
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _listener.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  Widget _buildLiveVisualizer() {
    final frame = _listener.spectrum;
    final isAnalyzing = _listener.phase == AudioListenerPhase.analyzing;
    final progress = (frame.elapsedMs / AudioListenerService.listenDurationMs)
        .clamp(0.0, 1.0);
    final barWeights = <double>[
      frame.bass * 0.7 + 0.15,
      frame.bass * 0.95 + 0.15,
      frame.mid * 0.8 + 0.18,
      frame.level * 1.0 + 0.15,
      frame.mid * 0.95 + 0.18,
      frame.treble * 0.9 + 0.15,
      frame.level * 0.9 + 0.18,
      frame.bass * 0.85 + 0.15,
      frame.mid * 0.75 + 0.18,
      frame.treble * 0.85 + 0.15,
      frame.level * 0.75 + 0.15,
      frame.bass * 0.65 + 0.15,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 108 + (frame.level * 26),
              height: 108 + (frame.level * 26),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: DundaColors.secondary.withValues(alpha: 0.12),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 84 + (frame.level * 14),
              height: 84 + (frame.level * 14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: DundaColors.secondary.withValues(alpha: 0.22),
              ),
            ),
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: DundaColors.secondary,
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.secondary.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: isAnalyzing
                  ? SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: DundaColors.onSecondary,
                      ),
                    )
                  : Icon(
                      Icons.graphic_eq_rounded,
                      size: 32,
                      color: DundaColors.onSecondary,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 36,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final weight in barWeights)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  width: 5,
                  height: (8 + (weight.clamp(0.0, 1.0) * 28)).clamp(6.0, 36.0),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _listener.statusMessage ?? 'Listening for music...',
          textAlign: TextAlign.center,
          style: DundaTypography.titleSm(
            color: DundaColors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isAnalyzing
              ? 'Matching acoustic signature against Dunda catalog...'
              : 'Hold your device near the speaker or play audio nearby',
          textAlign: TextAlign.center,
          style: DundaTypography.bodySm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(9999),
          child: LinearProgressIndicator(
            value: isAnalyzing ? null : progress,
            minHeight: 5,
            backgroundColor: DundaColors.surfaceDim,
            valueColor: AlwaysStoppedAnimation<Color>(DundaColors.secondary),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _listener.cancelListening();
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: DundaColors.onSurface,
                  side: BorderSide(color: DundaColors.outlineVariant),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cancel'),
              ),
            ),
            if (!isAnalyzing) ...[
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _listener.finishAndIdentify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DundaColors.secondary,
                    foregroundColor: DundaColors.onSecondary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: const Text('Identify Now'),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildIssueState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DundaColors.error.withValues(alpha: 0.14),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 30, color: DundaColors.error),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: DundaTypography.headlineMd(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: DundaTypography.bodySm(color: DundaColors.onSurfaceVariant),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DundaColors.onSurface,
                  side: BorderSide(color: DundaColors.outlineVariant),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Close'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _listener.startListening(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DundaColors.secondary,
                  foregroundColor: DundaColors.onSecondary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchedContent(AudioRecognitionResult result) {
    final matched = result.track;
    final isDownloaded = _appState.isSongDownloaded(matched.title);
    final recent = _listener.recentMatches;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 14,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${result.confidencePercent}% AUDIO MATCH',
                    style: DundaTypography.labelSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                result.sourceLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.close_rounded,
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DundaColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.8),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: DundaNetworkImage(
                  url: matched.artworkUrl,
                  width: 78,
                  height: 78,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matched.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      matched.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${matched.genreStationSubtitle} • ${matched.producerCredit}',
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
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: PressableScaleButton(
                pressedScale: 0.96,
                onTap: () {
                  _appState.selectTrackById(matched.id);
                  if (!_appState.isPlaying) {
                    _appState.togglePlayPause();
                  }
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/player');
                },
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: DundaColors.onSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Play Track',
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSecondary,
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
                onTap: () {
                  _appState.toggleDownloadSong(matched.title);
                  showDundaToast(
                    context,
                    isDownloaded
                        ? 'Removed "${matched.title}" from downloads'
                        : 'Downloaded "${matched.title}" & added to Library',
                  );
                },
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: isDownloaded
                        ? DundaColors.primaryContainer
                        : DundaColors.surface,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: DundaColors.surfaceDim.withValues(alpha: 0.9),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isDownloaded
                            ? Icons.download_done_rounded
                            : Icons.download_for_offline_outlined,
                        color: DundaColors.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isDownloaded ? 'Saved Offline' : 'Download',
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
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: () {
                final release = DundaAlbumData.forRelease(
                  title: matched.title,
                  artist: matched.artist,
                  imageUrl: matched.artworkUrl,
                );
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DundaAlbumDetailScreen(album: release),
                  ),
                );
              },
              icon: Icon(
                Icons.album_outlined,
                size: 18,
                color: DundaColors.onSurface,
              ),
              label: Text(
                'Open Release',
                style: DundaTypography.labelMd(
                  color: DundaColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _listener.startListening(),
              icon: Icon(
                Icons.refresh_rounded,
                size: 18,
                color: DundaColors.secondary,
              ),
              label: Text(
                'Listen Again',
                style: DundaTypography.labelMd(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (recent.length > 1) ...[
          const SizedBox(height: 6),
          Text(
            'RECENTLY IDENTIFIED',
            style: DundaTypography.labelSm(color: DundaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recent.length - 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final item = recent[idx + 1];
                return ActionChip(
                  label: Text(
                    '${item.track.title} • ${item.track.artist}',
                    style: DundaTypography.bodySm(color: DundaColors.onSurface),
                  ),
                  backgroundColor: DundaColors.surface,
                  onPressed: () {
                    _appState.selectTrackById(item.track.id);
                    Navigator.of(context).pop();
                    Navigator.of(context).pushNamed('/player');
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final phase = _listener.phase;

    Widget body;
    switch (phase) {
      case AudioListenerPhase.matched:
        final result = _listener.lastResult;
        body = result != null
            ? _buildMatchedContent(result)
            : _buildLiveVisualizer();
        break;
      case AudioListenerPhase.permissionDenied:
        body = _buildIssueState(
          icon: Icons.mic_off_rounded,
          title: 'Microphone Access Needed',
          subtitle: _listener.statusMessage ??
              'Grant microphone permission in device settings so Dunda can listen to nearby music.',
        );
        break;
      case AudioListenerPhase.noMatch:
        body = _buildIssueState(
          icon: Icons.hearing_disabled_rounded,
          title: 'No Music Detected',
          subtitle: _listener.statusMessage ??
              'Move closer to the speaker and tap Try Again.',
        );
        break;
      case AudioListenerPhase.error:
        body = _buildIssueState(
          icon: Icons.error_outline_rounded,
          title: 'Audio Listener Unavailable',
          subtitle: _listener.statusMessage ?? 'Please try again in a moment.',
        );
        break;
      case AudioListenerPhase.idle:
      case AudioListenerPhase.requestingPermission:
      case AudioListenerPhase.listening:
      case AudioListenerPhase.analyzing:
        body = _buildLiveVisualizer();
        break;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomPad + 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: DundaColors.outlineVariant.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          body,
        ],
      ),
    );
  }
}
