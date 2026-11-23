import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/library_toggle_button.dart';
import '../widgets/swipeable_song_row.dart';
import 'album_detail_screen.dart';

/// Represents a single song inside a playlist.
class DundaPlaylistTrack {
  final String id;
  final String title;
  final String artist;
  final String albumTitle;
  final String duration;
  final String imageUrl;

  const DundaPlaylistTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.albumTitle,
    required this.duration,
    required this.imageUrl,
  });
}

/// Full playlist model including creator attribution, tracklist, and footnote details.
class DundaPlaylistData {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String creatorName;
  final String creatorHandle;
  final bool isVerifiedCurator;
  final String curatorRole;
  final String createdDate;
  final String updatedLabel;
  final String totalDuration;
  final String moodTags;
  final String visibility;
  final String sizeLabel;
  final String imageUrl;
  final List<DundaPlaylistTrack> tracks;

  const DundaPlaylistData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.creatorName,
    required this.creatorHandle,
    this.isVerifiedCurator = false,
    required this.curatorRole,
    required this.createdDate,
    required this.updatedLabel,
    required this.totalDuration,
    required this.moodTags,
    required this.visibility,
    required this.sizeLabel,
    required this.imageUrl,
    required this.tracks,
  });

  int get trackCount => tracks.length;

  /// Shared catalog of playlists for My Library and Playlist Detail.
  static const List<DundaPlaylistData> catalog = [
    DundaPlaylistData(
      id: 'global_hits_2025',
      title: 'Global Hits 2025 Offline',
      subtitle: 'Yo Maps, Macky 2, Chile One',
      description:
          'The biggest Afro-Pop, Zed Beats, and chart-topping anthems hand-picked for non-stop offline playback.',
      creatorName: 'Dunda Editorial',
      creatorHandle: '@dunda_curators',
      isVerifiedCurator: true,
      curatorRole: 'Official Editorial Playlist',
      createdDate: 'January 12, 2025',
      updatedLabel: 'Updated Today',
      totalDuration: '28 min 34 sec',
      moodTags: 'Afro-Pop • Zed Beats • Hits',
      visibility: 'Public • Offline Ready',
      sizeLabel: '68 MB',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBvoQOT9tZCL7zTWWsnCPmYtPtjRw4JuEpjVhxhX3J6OStScOB3Tkpswj3FrEIpN5VH4wWPL466jjNkUCwFzbd7_t9-Lh6bczpHsSK0VHOoFmahyXcSwUI653sdbYmr1wS5KYxdpiLBtSHY61HnbZBxRbZkbFSpRE1YRMyMlTFPWOm4cZUqbvjuHiXoS3YzKAv0VEmdFv-459dnovaxJEfhZ4fref0DUDneupS-TuU',
      tracks: [
        DundaPlaylistTrack(
          id: 'gh_1',
          title: 'Aweah (Acoustic VIP)',
          artist: 'Yo Maps',
          albumTitle: 'Try Again (Deluxe)',
          duration: '3:42',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDUTLNsoJyl2H22CTfOxNjQDwWwFl5Z7JqF0OAVnTr2VQg-8_Rm0ev5JfjFF0heONMOxc45A_-NQrT7zqAsCPRBsTa6cOuF4FlmCtRRxuyHl29HeEsz1s0s-q0a9WzVjP0zzxBTSlJ7KVYIQiIh2ReWryeQoU2B106sjN9pjczGAUfkTsZ0-SlblOVq1C951jLHEiJP4fvAFCuuECwyNUrVi3fWBjUKlWbIiQTBpOE',
        ),
        DundaPlaylistTrack(
          id: 'gh_2',
          title: 'So Che',
          artist: 'Macky 2',
          albumTitle: 'Olijaba Sessions',
          duration: '3:12',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDntsF6psF2BxLtfnbSfXaiTc4po1dEQjUy0Gz0Vl_xrn6bHRr87aLTl4GYrS9kdT8As33gHl44ftVb3Q7HAQX8802DwAAW9uwgOa6yPiITf24-e4nJ2HYL958QASXF_SoFAcFVG4xO94sBL1o7IfHDas6_RoQ4-kjJ0CfOqvSfOGN16F9OLsBRubvxCdmTogKyCGo83UJ_nqzTVZekJBL_FI-055WLoet-CuUR_XA',
        ),
        DundaPlaylistTrack(
          id: 'gh_3',
          title: 'Kondwa',
          artist: 'Chile One MrZambia',
          albumTitle: 'Boy From Chililabombwe',
          duration: '3:49',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
        ),
        DundaPlaylistTrack(
          id: 'gh_4',
          title: 'Ku Wire',
          artist: 'Slapdee ft. 408 Empire',
          albumTitle: 'Mother Tongue',
          duration: '3:48',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuC9vhe_xY6T7KXWLJvr7BQxH3gYbhOuAa_daP2WUk4ihRQsnU5jldhk4zIajvMPWEyicDso801Fg1OHTGSoyId9y_ZprnxhBxrUeBm3XjoCkRIlBRTvT9C-_aNlBDPHBGl8sM49TKpsVfaO1EfjU7wfHiT0KtefAq7jr5wGgDwLHvJvChw7ag3mGnbP2qmaGOc1dRvuO9cDvgHNJ5XaG-rT8eNsJYv_2KZSuwAkmpk',
        ),
        DundaPlaylistTrack(
          id: 'gh_5',
          title: 'Lover',
          artist: 'Towela Kaira',
          albumTitle: 'Amalango',
          duration: '3:18',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAiiMwCtejRcCaCy_S9yRcPjrmZ9toWREQQ1hTJfA6QR5g-2VEemRyTCinfqKBwFvy2wxwY4lN3-AReB6-Ylb9tWB2RfhFMAZppGL6LCjzgIg92bqV_lbTdOkCNOPYmN_x7PtwwKNsLn53s8GW5sGSieGDFdw1SU-SSb2PKzZ-MkO9MvyFSHguQNcG5h9rYWnllrjwqa-zomFJbzXC1HuX3XkAJkkJdYzmdDlFWNEQ',
        ),
        DundaPlaylistTrack(
          id: 'gh_6',
          title: 'Mutima Wanga',
          artist: 'Chef 187',
          albumTitle: 'Broke Nolunger',
          duration: '3:35',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBejKZOu-Aup2Z_uzsWOlmbm5_mP1aJELLJNhGz7XC2IEGAOazFVDRuYHtUzVA2J7A8LnV0alYFJbLBcowpyYSblLFtpqVLCb3J9aJKvF3QP0ovpDT-Tt-i7vWLpv5rj6CQ8qOMMPE9Ma361byrluHsrkOOXgRPz1q8_8hhxQIXQu9DPD4TW-VFz__miGy_xRsiApnAGTX6e4NnP0qt4B3INXsDXtskqU0pkNZa4v0',
        ),
      ],
    ),
    DundaPlaylistData(
      id: 'auto_commute_mix',
      title: 'Auto-Commute Mix',
      subtitle: 'Updated daily for transit',
      description:
          'Smart high-energy commuter blend built from your most-replayed morning and evening travel tracks.',
      creatorName: 'Chileshe Mwewa',
      creatorHandle: '@chileshe_beats',
      isVerifiedCurator: false,
      curatorRole: 'Personal Smart Playlist',
      createdDate: 'February 3, 2025',
      updatedLabel: 'Updated Daily',
      totalDuration: '21 min 15 sec',
      moodTags: 'Commute • Hip-Hop • Upbeat',
      visibility: 'Private • Offline Ready',
      sizeLabel: '49 MB',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCX3sKwFT_RJerV9s56tlrus8hApvGFaLuI2pSuuY8Q7G3MOLMHyqra71iDpvvQj22MPOkyDrjpsH6T1-DFUW2XFC_kafPIQBhNRWg8skMEtwgQobWw2jx2CJNz4bvd5QtLGPZRWoFpz015LEtnUCveR0TtZhwU43gKrEg30v-x6iqPwdpyrbcDWJd3iJTF6o8i7OHasOX0j1R29UCwyG0m-qfZAjYyPGg2EL-3IXw',
      tracks: [
        DundaPlaylistTrack(
          id: 'ac_1',
          title: 'Fwedede',
          artist: 'Dizmo ft. Jae Cash',
          albumTitle: 'Street Chronicles',
          duration: '3:24',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
        ),
        DundaPlaylistTrack(
          id: 'ac_2',
          title: 'Petticoat',
          artist: 'Chef 187',
          albumTitle: 'Broke Nolunger',
          duration: '3:58',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
        ),
        DundaPlaylistTrack(
          id: 'ac_3',
          title: 'Fuba',
          artist: 'Cleo Ice Queen',
          albumTitle: 'Amapiano Weekend Stash',
          duration: '2:56',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBxOUZP_aqF3wQydaRYsNq6D15K_cGBzCFY3YOG5vPKS1l8eSH-diib9r8kbzr9KJ8Alrr2wkJfkLYMNMMQiR_9FodQIDurSVGVoV-VKg2UQK7FrqnbOHUGIp4fCQoNKVfeD0cU61EAuxVIDMn2AYmtEqH9SpLHu07lM7XmCyzqqclDGVVaPXHmsJNw4vyfbGvke67-G9vcWu0OI_m0S5qwo45gvZv1j-6eP3oe-Fg',
        ),
        DundaPlaylistTrack(
          id: 'ac_4',
          title: 'So Chabe',
          artist: 'Yo Maps',
          albumTitle: 'Try Again (Deluxe)',
          duration: '3:28',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBKhbWAT3V-SxEd5-GkbUPrmXaQWMC5PxnYUC7WW2RzWEWASdu-eubP0iqdtZVDuYwFUANgnxVsFH0LvXFKSbQpAo6lvOxuz94pjTvvn35CBe57NnGJRTXy8UYJ0_qJwq8JF8LHUv2urtRIaoIei_REc3mDUvQEoQ8dUT9890Z6IRWV_1OlXJt4PgATmOEPSPP0jmGn1Nm0XGvUUWgEtXYN8sJFMklh9fGjhVrAhnM',
        ),
        DundaPlaylistTrack(
          id: 'ac_5',
          title: 'Teti Mpepule',
          artist: 'Pompi & Mag44',
          albumTitle: 'Sunday Soul & Gospel',
          duration: '4:05',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAq_ci2Fz23i9qO6FvBu4dXhRRt1GQMdT9KiOrKmwB9sgQYguvXZR2SEcb0c0YAaIbl9Ma3-Q6UyLvVwrxFbMzRPmOBAUfl5gSSd6x1_AXOCIb3ubSpCj4jXOqxeSpcZLlwPVVhCgNh49Nd8hh0cC_jFWq98qRfwvTwSIZWphA8urAcGIqO8NbIcXvutttjdpm-2r5jIMiwXicP_7QC5MRMahJqkj3jkhv7sjWsyeY',
        ),
      ],
    ),
    DundaPlaylistData(
      id: 'drive_time_mix',
      title: 'Drive Time Mix',
      subtitle: 'Smooth Afrobeats & R&B',
      description:
          'Cruising rhythms, warm basslines, and melodic Afro-R&B curated for highway drives and golden-hour traffic.',
      creatorName: 'DJ Showstar',
      creatorHandle: '@djshowstar_zm',
      isVerifiedCurator: true,
      curatorRole: 'Guest DJ Mix',
      createdDate: 'December 5, 2024',
      updatedLabel: 'Updated 3 days ago',
      totalDuration: '19 min 48 sec',
      moodTags: 'Afrobeats • R&B • Cruise',
      visibility: 'Public • Offline Ready',
      sizeLabel: '44 MB',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCYrC5zbehIhn8RSMXZAbnEMmZiUl44E-_DuQ-Goc9X3kMlVnjkb026u8QYdyAgcTVEHjXhRE6GfskSP_DmozhnBbdx5xiGNSQIlDUKXjIkAPBRgHXa7gzGiIMtAd2OPEP8erkI60K9zeMmilheZ495R56k9NN-EbDJwQklbJ0utzBeriE7pXayvLVsfLF7C0dyHtYepmce5-Y2RxAzpLm5MynvGkDPp7LfmB7Rmx0',
      tracks: [
        DundaPlaylistTrack(
          id: 'dt_1',
          title: 'Try Again (feat. Abel Chungu)',
          artist: 'Yo Maps ft. Abel Chungu',
          albumTitle: 'Try Again (Deluxe)',
          duration: '4:12',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBKhbWAT3V-SxEd5-GkbUPrmXaQWMC5PxnYUC7WW2RzWEWASdu-eubP0iqdtZVDuYwFUANgnxVsFH0LvXFKSbQpAo6lvOxuz94pjTvvn35CBe57NnGJRTXy8UYJ0_qJwq8JF8LHUv2urtRIaoIei_REc3mDUvQEoQ8dUT9890Z6IRWV_1OlXJt4PgATmOEPSPP0jmGn1Nm0XGvUUWgEtXYN8sJFMklh9fGjhVrAhnM',
        ),
        DundaPlaylistTrack(
          id: 'dt_2',
          title: 'Lover',
          artist: 'Towela Kaira',
          albumTitle: 'Amalango',
          duration: '3:18',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAiiMwCtejRcCaCy_S9yRcPjrmZ9toWREQQ1hTJfA6QR5g-2VEemRyTCinfqKBwFvy2wxwY4lN3-AReB6-Ylb9tWB2RfhFMAZppGL6LCjzgIg92bqV_lbTdOkCNOPYmN_x7PtwwKNsLn53s8GW5sGSieGDFdw1SU-SSb2PKzZ-MkO9MvyFSHguQNcG5h9rYWnllrjwqa-zomFJbzXC1HuX3XkAJkkJdYzmdDlFWNEQ',
        ),
        DundaPlaylistTrack(
          id: 'dt_3',
          title: 'Komando (Live Band Edit)',
          artist: 'Yo Maps',
          albumTitle: 'Komando (Live Sessions)',
          duration: '3:58',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
        ),
        DundaPlaylistTrack(
          id: 'dt_4',
          title: 'Blessings',
          artist: 'Pompi',
          albumTitle: 'Sunday Soul & Gospel',
          duration: '3:54',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDsRvbNS9s9i8hwny8FW7BBv8r3RgPb5lLVQpqILc2WbuHJZnH-mex6rwOWIpfq3g2srDkPbYMFrZt-fbDvMAiHQH8mi0wGm-V5a_gJHy36MKDWu7SCPPdQ5dF-aZfkgCVZIwvD6nxa91K9EYsFf8ME9shI5oPRG7ZrpWvWnmHVI1tYp0W1WbygCXlGLUcZLzdrWa1VnL5UvlySVbfOMoVn64Q_u7bLmUjgxoN2GJU',
        ),
      ],
    ),
    DundaPlaylistData(
      id: 'late_night_afrobeats',
      title: 'Late Night Afrobeats',
      subtitle: 'Chill studio vibes',
      description:
          'Deep Amapiano pads, soulful Afro-fusion, and mellow midnight grooves made for unwinding after hours.',
      creatorName: 'Chileshe Mwewa',
      creatorHandle: '@chileshe_beats',
      isVerifiedCurator: false,
      curatorRole: 'Created by You',
      createdDate: 'October 22, 2024',
      updatedLabel: 'Updated 1 week ago',
      totalDuration: '18 min 05 sec',
      moodTags: 'Chill • Afro-Soul • Late Night',
      visibility: 'Public • Offline Ready',
      sizeLabel: '54 MB',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAa_GmxGa-caVOJ0hKjETQFJgdcjHNPya4LrbsSm8vbr8xabrYRUKNLrq-6U3BdNSyBcrFClq-ZAxwuEG4C7TdPsDcu89LR95uVTXicReTksCcF6dCBJg9LFBOyyBXIJbYPvkpWl0S9tbTQbyRR3RKd-1oViJPsEULpr9ga4TQtYlnDwt26O72C7uFeKUEcSp6NkCm2N58SkPRfX1Kf52E1k1CO0A8OUgFzZ_l6S0U',
      tracks: [
        DundaPlaylistTrack(
          id: 'ln_1',
          title: 'Aweah (Acoustic VIP)',
          artist: 'Yo Maps',
          albumTitle: 'Try Again (Deluxe)',
          duration: '3:42',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDUTLNsoJyl2H22CTfOxNjQDwWwFl5Z7JqF0OAVnTr2VQg-8_Rm0ev5JfjFF0heONMOxc45A_-NQrT7zqAsCPRBsTa6cOuF4FlmCtRRxuyHl29HeEsz1s0s-q0a9WzVjP0zzxBTSlJ7KVYIQiIh2ReWryeQoU2B106sjN9pjczGAUfkTsZ0-SlblOVq1C951jLHEiJP4fvAFCuuECwyNUrVi3fWBjUKlWbIiQTBpOE',
        ),
        DundaPlaylistTrack(
          id: 'ln_2',
          title: 'Fuba',
          artist: 'Cleo Ice Queen',
          albumTitle: 'Amapiano Weekend Stash',
          duration: '2:56',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBxOUZP_aqF3wQydaRYsNq6D15K_cGBzCFY3YOG5vPKS1l8eSH-diib9r8kbzr9KJ8Alrr2wkJfkLYMNMMQiR_9FodQIDurSVGVoV-VKg2UQK7FrqnbOHUGIp4fCQoNKVfeD0cU61EAuxVIDMn2AYmtEqH9SpLHu07lM7XmCyzqqclDGVVaPXHmsJNw4vyfbGvke67-G9vcWu0OI_m0S5qwo45gvZv1j-6eP3oe-Fg',
        ),
        DundaPlaylistTrack(
          id: 'ln_3',
          title: 'Lover',
          artist: 'Towela Kaira',
          albumTitle: 'Amalango',
          duration: '3:18',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAiiMwCtejRcCaCy_S9yRcPjrmZ9toWREQQ1hTJfA6QR5g-2VEemRyTCinfqKBwFvy2wxwY4lN3-AReB6-Ylb9tWB2RfhFMAZppGL6LCjzgIg92bqV_lbTdOkCNOPYmN_x7PtwwKNsLn53s8GW5sGSieGDFdw1SU-SSb2PKzZ-MkO9MvyFSHguQNcG5h9rYWnllrjwqa-zomFJbzXC1HuX3XkAJkkJdYzmdDlFWNEQ',
        ),
        DundaPlaylistTrack(
          id: 'ln_4',
          title: 'Teti Mpepule',
          artist: 'Pompi & Mag44',
          albumTitle: 'Sunday Soul & Gospel',
          duration: '4:05',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAq_ci2Fz23i9qO6FvBu4dXhRRt1GQMdT9KiOrKmwB9sgQYguvXZR2SEcb0c0YAaIbl9Ma3-Q6UyLvVwrxFbMzRPmOBAUfl5gSSd6x1_AXOCIb3ubSpCj4jXOqxeSpcZLlwPVVhCgNh49Nd8hh0cC_jFWq98qRfwvTwSIZWphA8urAcGIqO8NbIcXvutttjdpm-2r5jIMiwXicP_7QC5MRMahJqkj3jkhv7sjWsyeY',
        ),
      ],
    ),
  ];
}

/// Playlist Detail Screen with cover hero, creator attribution, playable songs,
/// and structured playlist metadata in the footnote at the bottom.
class DundaPlaylistDetailScreen extends StatefulWidget {
  final DundaPlaylistData playlist;

  const DundaPlaylistDetailScreen({
    super.key,
    required this.playlist,
  });

  @override
  State<DundaPlaylistDetailScreen> createState() =>
      _DundaPlaylistDetailScreenState();
}

class _DundaPlaylistDetailScreenState extends State<DundaPlaylistDetailScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  String? _activeTrackId;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
    if (widget.playlist.tracks.isNotEmpty) {
      _activeTrackId = widget.playlist.tracks.first.id;
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    super.dispose();
  }

  bool _isEditingTracks = false;

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  List<DundaPlaylistSongEntry> _defaultEntries(DundaPlaylistData playlist) {
    return playlist.tracks
        .map(
          (t) => DundaPlaylistSongEntry(
            id: t.id,
            title: t.title,
            artist: t.artist,
            albumTitle: t.albumTitle,
            duration: t.duration,
            imageUrl: t.imageUrl,
          ),
        )
        .toList();
  }

  List<DundaPlaylistTrack> _resolvedTracks(DundaPlaylistData playlist) {
    return _appState
        .resolvePlaylistTracks(playlist.id, _defaultEntries(playlist))
        .map(
          (e) => DundaPlaylistTrack(
            id: e.id,
            title: e.title,
            artist: e.artist,
            albumTitle: e.albumTitle,
            duration: e.duration,
            imageUrl: e.imageUrl,
          ),
        )
        .toList();
  }

  void _openQuickAddSongSheet(DundaPlaylistData playlist) {
    final defaults = _defaultEntries(playlist);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DundaColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add Songs to ${playlist.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: DundaStateController.catalogTracks.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: DundaColors.surfaceDim.withValues(alpha: 0.8),
                    ),
                    itemBuilder: (_, idx) {
                      final cat = DundaStateController.catalogTracks[idx];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Image.network(
                              cat.artworkUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: DundaColors.primaryContainer,
                                child: const Icon(
                                  Icons.music_note_rounded,
                                  color: DundaColors.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          cat.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          cat.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(
                          Icons.add_rounded,
                          color: DundaColors.secondary,
                        ),
                        onTap: () {
                          _appState.addTrackToPlaylist(
                            playlistId: playlist.id,
                            baseDefaults: defaults,
                            track: DundaPlaylistSongEntry(
                              id: 'cat_${cat.id}',
                              title: cat.title,
                              artist: cat.artist,
                              albumTitle: cat.genreStationSubtitle,
                              duration: cat.formattedDuration,
                              imageUrl: cat.artworkUrl,
                            ),
                          );
                          Navigator.of(sheetCtx).pop();
                          showDundaToast(
                            context,
                            'Added "${cat.title}" to "${playlist.title}"',
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];

  String _creatorInitials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'D';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _playTrack(DundaPlaylistTrack track, {bool openPlayer = false}) {
    setState(() => _activeTrackId = track.id);
    _appState.selectTrackByTitle(track.title);
    if (!_appState.isPlaying) {
      _appState.togglePlayPause();
    }
    if (openPlayer) {
      Navigator.of(context).pushNamed('/player');
    }
  }

  void _toggleTrackPlayPause(DundaPlaylistTrack track) {
    if (_activeTrackId == track.id) {
      _appState.togglePlayPause();
    } else {
      _playTrack(track);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final playlist = widget.playlist;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 72,
                bottom: bottomPadding + 108,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Playlist Cover & Creator Hero at Top
                    _buildPlaylistCoverHero(playlist),
                    const SizedBox(height: 18),

                    // Play & Shuffle Actions
                    _buildActionRow(playlist),
                    const SizedBox(height: 20),

                    // Songs Section Header
                    Builder(
                      builder: (context) {
                        final tracks = _resolvedTracks(playlist);
                        return Row(
                          children: [
                            Container(
                              width: 4,
                              height: 22,
                              decoration: BoxDecoration(
                                color: DundaColors.secondary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Songs • ${tracks.length}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            PressableScaleButton(
                              key: const Key('playlist_quick_add_song_button'),
                              pressedScale: 0.94,
                              onTap: () => _openQuickAddSongSheet(playlist),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: DundaColors.surfaceDim,
                                  ),
                                ),
                                child: Text(
                                  '+ Add',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.secondary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            PressableScaleButton(
                              key: const Key('playlist_edit_mode_button'),
                              pressedScale: 0.94,
                              onTap: () => setState(
                                () => _isEditingTracks = !_isEditingTracks,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _isEditingTracks
                                      ? DundaColors.secondary
                                      : DundaColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: DundaColors.surfaceDim,
                                  ),
                                ),
                                child: Text(
                                  _isEditingTracks ? 'Done' : 'Edit',
                                  style: DundaTypography.labelSm(
                                    color: _isEditingTracks
                                        ? DundaColors.primary
                                        : DundaColors.onSurface,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),

                    // Playlist Songs Card
                    _buildTrackListCard(playlist),
                    const SizedBox(height: 24),

                    // Playlist Metadata Footnote at Bottom
                    _buildPlaylistFootnote(playlist),
                  ],
                ),
              ),
            ),
          ),

          // Sticky Centered Top Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPadding, playlist),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 10,
            child: _buildMiniPlayer(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding, DundaPlaylistData playlist) {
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
                        playlist.title,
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DownloadOfflineIcon(
                            size: 22,
                            buttonSize: 40,
                            color: DundaColors.onSurface,
                            isDownloaded:
                                _appState.isPlaylistDownloaded(playlist.id),
                            onToggle: () {
                              final wasDownloaded =
                                  _appState.isPlaylistDownloaded(playlist.id);
                              _appState.toggleDownloadPlaylist(
                                playlist.id,
                                trackTitles:
                                    playlist.tracks.map((t) => t.title),
                              );
                              showDundaToast(
                                context,
                                wasDownloaded
                                    ? 'Removed "${playlist.title}" from downloads'
                                    : 'Downloaded "${playlist.title}" & added to Library',
                              );
                            },
                          ),
                          LibraryToggleButton(
                            isInLibrary:
                                _appState.isPlaylistInLibrary(playlist.id),
                            onToggle: () {
                              final wasInLibrary =
                                  _appState.isPlaylistInLibrary(playlist.id);
                              _appState.togglePlaylistInLibrary(playlist.id);
                              showDundaToast(
                                context,
                                wasInLibrary
                                    ? 'Removed "${playlist.title}" from Library'
                                    : 'Added "${playlist.title}" to Library',
                              );
                            },
                          ),
                        ],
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

  Widget _buildPlaylistCoverHero(DundaPlaylistData playlist) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double coverSize = math.min(constraints.maxWidth * 0.64, 232);

        return Column(
          children: [
            Container(
              width: coverSize,
              height: coverSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.secondary.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                playlist.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: DundaColors.primaryContainer,
                  child: const Icon(
                    Icons.queue_music_rounded,
                    color: DundaColors.secondary,
                    size: 72,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                'PLAYLIST • ${playlist.updatedLabel.toUpperCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w800,
                ).copyWith(letterSpacing: 0.9),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              playlist.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.headlineXl(
                color: DundaColors.onSurface,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),

            // Creator Attribution Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: _cardShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: DundaColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _creatorInitials(playlist.creatorName),
                      style: DundaTypography.labelSm(
                        color: DundaColors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Created by ${playlist.creatorName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (playlist.isVerifiedCurator) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: DundaColors.secondary,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              playlist.description,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(height: 1.4),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionRow(DundaPlaylistData playlist) {
    return Row(
      children: [
        Expanded(
          child: PressableScaleButton(
            pressedScale: 0.97,
            onTap: () {
              final tracks = _resolvedTracks(playlist);
              if (tracks.isNotEmpty) {
                _playTrack(tracks.first, openPlayer: true);
              }
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 22,
                    color: DundaColors.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Play Playlist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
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
            pressedScale: 0.97,
            onTap: () {
              if (!_appState.isShuffleEnabled) {
                _appState.toggleShuffle();
              }
              final tracks = _resolvedTracks(playlist);
              if (tracks.isNotEmpty) {
                _playTrack(tracks.last, openPlayer: true);
              }
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shuffle_rounded,
                    size: 20,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Shuffle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackListCard(DundaPlaylistData playlist) {
    final tracks = _resolvedTracks(playlist);
    final defaults = _defaultEntries(playlist);
    if (tracks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.7),
          ),
          boxShadow: _cardShadow,
        ),
        child: Column(
          children: [
            const Icon(
              Icons.library_music_outlined,
              size: 36,
              color: DundaColors.secondary,
            ),
            const SizedBox(height: 10),
            Text(
              'No songs in this playlist yet',
              textAlign: TextAlign.center,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Explore songs or albums to start adding tracks.',
              textAlign: TextAlign.center,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ),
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
        boxShadow: _cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < tracks.length; i++) ...[
            SwipeableSongRow(
              songKey: 'playlist_${playlist.id}_${tracks[i].id}',
              songTitle: tracks[i].title,
              child: _buildTrackRow(
                tracks[i],
                playlist: playlist,
                defaults: defaults,
                index: i,
                totalCount: tracks.length,
              ),
            ),
            if (i < tracks.length - 1)
              Divider(
                height: 1,
                indent: 72,
                endIndent: 12,
                color: DundaColors.surfaceDim.withValues(alpha: 0.9),
              ),
          ],
        ],
      ),
    );
  }

  void _openTrackRelease(DundaPlaylistTrack track) {
    final release = DundaAlbumData.forRelease(
      title: track.title,
      artist: track.artist,
      imageUrl: track.imageUrl,
      albumTitle: track.albumTitle,
      duration: track.duration,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DundaAlbumDetailScreen(album: release),
      ),
    );
  }

  Widget _buildTrackRow(
    DundaPlaylistTrack track, {
    required DundaPlaylistData playlist,
    required List<DundaPlaylistSongEntry> defaults,
    required int index,
    required int totalCount,
  }) {
    final isCurrent = _activeTrackId == track.id;
    final isPlayingCurrent = isCurrent && _appState.isPlaying;

    return InkWell(
      onTap: () => _openTrackRelease(track),
      child: Container(
        color: isCurrent
            ? DundaColors.primaryContainer.withValues(alpha: 0.18)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Image.network(
                  track.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: DundaColors.primaryContainer,
                    child: const Icon(
                      Icons.music_note_rounded,
                      color: DundaColors.secondary,
                    ),
                  ),
                ),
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
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: isCurrent
                                ? DundaColors.secondary
                                : DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.graphic_eq_rounded,
                          size: 14,
                          color: DundaColors.secondary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${track.artist} • ${track.albumTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            if (_isEditingTracks) ...[
              IconButton(
                key: Key('move_up_track_${track.id}'),
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: index > 0
                    ? () => _appState.reorderPlaylistTrack(
                          playlistId: playlist.id,
                          oldIndex: index,
                          newIndex: index - 1,
                          baseDefaults: defaults,
                        )
                    : null,
                icon: Icon(
                  Icons.arrow_upward_rounded,
                  color: index > 0
                      ? DundaColors.secondary
                      : DundaColors.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
              IconButton(
                key: Key('move_down_track_${track.id}'),
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: index < totalCount - 1
                    ? () => _appState.reorderPlaylistTrack(
                          playlistId: playlist.id,
                          oldIndex: index,
                          newIndex: index + 1,
                          baseDefaults: defaults,
                        )
                    : null,
                icon: Icon(
                  Icons.arrow_downward_rounded,
                  color: index < totalCount - 1
                      ? DundaColors.secondary
                      : DundaColors.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
              IconButton(
                key: Key('remove_playlist_track_${track.id}'),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                onPressed: () {
                  _appState.removeTrackFromPlaylist(
                    playlistId: playlist.id,
                    trackId: track.id,
                    baseDefaults: defaults,
                  );
                  showDundaToast(
                    context,
                    'Removed "${track.title}" from "${playlist.title}"',
                  );
                },
                icon: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: DundaColors.error,
                ),
              ),
            ] else ...[
              AddToLibraryIcon(
                size: 18,
                isInLibrary: _appState.isSongInLibrary(track.title),
                onAdd: () {
                  _appState.addSongToLibrary(track.title);
                  showDundaToast(context, 'Added "${track.title}" to Songs');
                },
              ),
              DownloadOfflineIcon(
                size: 18,
                buttonSize: 28,
                isDownloaded: _appState.isSongDownloaded(track.title),
                onToggle: () {
                  final wasDownloaded = _appState.isSongDownloaded(track.title);
                  _appState.toggleDownloadSong(track.title);
                  showDundaToast(
                    context,
                    wasDownloaded
                        ? 'Removed "${track.title}" from downloads'
                        : 'Downloaded "${track.title}" & added to Library',
                  );
                },
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 36,
                child: Text(
                  track.duration,
                  textAlign: TextAlign.right,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(fontSize: 11.5),
                ),
              ),
              const SizedBox(width: 10),
              PressableScaleButton(
                pressedScale: 0.90,
                onTap: () => _toggleTrackPlayPause(track),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? DundaColors.secondary
                        : DundaColors.surfaceDim,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlayingCurrent
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                    color:
                        isCurrent ? DundaColors.primary : DundaColors.onSurface,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistFootnote(DundaPlaylistData playlist) {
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
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: DundaColors.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PLAYLIST INFORMATION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFootnoteRow(
            'Created By',
            '${playlist.creatorName} (${playlist.creatorHandle})',
          ),
          const SizedBox(height: 6),
          _buildFootnoteRow('Curator Type', playlist.curatorRole),
          const SizedBox(height: 6),
          _buildFootnoteRow('Created On', playlist.createdDate),
          const SizedBox(height: 6),
          _buildFootnoteRow('Last Updated', playlist.updatedLabel),
          const SizedBox(height: 6),
          _buildFootnoteRow(
            'Tracks & Runtime',
            '${playlist.trackCount} ${playlist.trackCount == 1 ? 'song' : 'songs'} • ${playlist.totalDuration}',
          ),
          const SizedBox(height: 6),
          _buildFootnoteRow('Mood & Vibe', playlist.moodTags),
          const SizedBox(height: 6),
          _buildFootnoteRow(
            'Availability',
            '${playlist.visibility} (${playlist.sizeLabel})',
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: DundaColors.surfaceDim.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 10),
          Text(
            'Curated on Dunda Music & FM. Track availability and offline storage footprint update automatically when songs are added or removed.',
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(fontSize: 11.5, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildFootnoteRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniPlayer() {
    return const DundaMiniPlayer(
      padding: EdgeInsets.symmetric(horizontal: 12),
    );
  }
}
