import 'package:flutter/material.dart';

class ArtistPortalRelease {
  final String id;
  final String title;
  final String type; // Single, EP, Album
  final String status; // Live, Scheduled, In Review
  final String releaseDateLabel;
  final String isrcCode;
  final String genre;
  final int streams;
  final int saves;
  final bool explicit;
  final bool pitchedToEditorial;
  final String artworkUrl;
  final List<String> trackTitles;

  const ArtistPortalRelease({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.releaseDateLabel,
    required this.isrcCode,
    required this.genre,
    required this.streams,
    required this.saves,
    this.explicit = false,
    this.pitchedToEditorial = false,
    required this.artworkUrl,
    this.trackTitles = const [],
  });

  ArtistPortalRelease copyWith({
    String? status,
    bool? pitchedToEditorial,
    int? streams,
    int? saves,
  }) {
    return ArtistPortalRelease(
      id: id,
      title: title,
      type: type,
      status: status ?? this.status,
      releaseDateLabel: releaseDateLabel,
      isrcCode: isrcCode,
      genre: genre,
      streams: streams ?? this.streams,
      saves: saves ?? this.saves,
      explicit: explicit,
      pitchedToEditorial: pitchedToEditorial ?? this.pitchedToEditorial,
      artworkUrl: artworkUrl,
      trackTitles: trackTitles,
    );
  }
}

class ArtistPortalPayoutRecord {
  final String id;
  final String reference;
  final String method;
  final String destination;
  final double amountZmw;
  final String dateLabel;
  final String status;

  const ArtistPortalPayoutRecord({
    required this.id,
    required this.reference,
    required this.method,
    required this.destination,
    required this.amountZmw,
    required this.dateLabel,
    required this.status,
  });
}

class ArtistPortalEvent {
  final String id;
  final String title;
  final String cityVenue;
  final String dateLabel;
  final int ticketsSold;
  final int capacity;
  final int ticketPriceZmw;

  const ArtistPortalEvent({
    required this.id,
    required this.title,
    required this.cityVenue,
    required this.dateLabel,
    required this.ticketsSold,
    required this.capacity,
    required this.ticketPriceZmw,
  });
}

class ArtistPortalFanMessage {
  final String id;
  final String fanName;
  final String city;
  final String message;
  final String timeAgo;
  final bool isPinned;
  final String? replyText;

  const ArtistPortalFanMessage({
    required this.id,
    required this.fanName,
    required this.city,
    required this.message,
    required this.timeAgo,
    this.isPinned = false,
    this.replyText,
  });

  ArtistPortalFanMessage copyWith({
    bool? isPinned,
    String? replyText,
  }) {
    return ArtistPortalFanMessage(
      id: id,
      fanName: fanName,
      city: city,
      message: message,
      timeAgo: timeAgo,
      isPinned: isPinned ?? this.isPinned,
      replyText: replyText ?? this.replyText,
    );
  }
}

class ArtistPortalTeamMember {
  final String id;
  final String name;
  final String role;
  final String email;

  const ArtistPortalTeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
  });
}

/// Centralized reactive state controller for the Dunda Artist Portal screens.
class ArtistPortalController extends ChangeNotifier {
  ArtistPortalController._internal();

  static final ArtistPortalController instance =
      ArtistPortalController._internal();

  static const String defaultCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCzZ_4Pq7L3RtArCkTHSCzZucw-HYMh1NRB3BLrplponCixFQOICDC1C-3FHmUv9wvolIknhqnDnpbmqMbX_2T_H8r7J4FaSc8YkXqhYtNcGRd2ry5jnI_hRC-aBURWzIHwtDplA9dg7WEjTDesrwxQIKjq4VUpKxo9xFnUObywZSLk3lUQnLEWmev_r_Zmqe5nZQpt4DF0K3kM1lXELye4rO4s6yWg2HVNF7Huv0U';

  static const String altCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDNdJmwARs1-DM2CbZYUHm8OYI62rs90trjwL9PG3bnO31jP_FRj07feOQnCIiyYvBP_cJXSz22NhiK0HmNJzJJ1sToM1rKTEY2viigSQxlWtb-bJ5XhIJEP0BBuhmhSCXV5x5cBIbBGC2v-WU1sR2esHI350zBLqpGnI3qr1TBKb51LZ-5Ry1FydC0R5UquEQXzdNRoT6f37VeiwMi6QbpzncJLHYo6mhEYBbhqzM';

  String _artistName = 'Yo Maps';
  String _artistHandle = '@yomaps_official';
  String _city = 'Lusaka, Zambia';
  String _bookingEmail = 'bookings@yomapsmusic.zm';
  String _bio =
      'Multi-award-winning Zambian Afro-Pop singer, songwriter, and studio producer blending live Kalindula harmonies with modern street drums.';
  bool _isVerified = true;

  String _selectedPeriod = '28D';
  int _liveListenersNow = 1842;
  int _monthlyListeners = 684200;
  int _totalStreams = 14820400;
  int _playlistAdds = 92410;
  double _availableBalanceZmw = 48920.00;
  double _pendingBalanceZmw = 12450.00;
  double _lifetimeEarningsZmw = 318640.00;

  late List<ArtistPortalRelease> _releases = _initialReleases();
  late List<ArtistPortalPayoutRecord> _payouts = _initialPayouts();
  late List<ArtistPortalEvent> _events = _initialEvents();
  late List<ArtistPortalFanMessage> _fanMessages = _initialFanMessages();
  late List<ArtistPortalTeamMember> _teamMembers = _initialTeamMembers();

  String get artistName => _artistName;
  String get artistHandle => _artistHandle;
  String get city => _city;
  String get bookingEmail => _bookingEmail;
  String get bio => _bio;
  bool get isVerified => _isVerified;
  String get selectedPeriod => _selectedPeriod;
  int get liveListenersNow => _liveListenersNow;
  int get monthlyListeners => _monthlyListeners;
  int get totalStreams => _totalStreams;
  int get playlistAdds => _playlistAdds;
  double get availableBalanceZmw => _availableBalanceZmw;
  double get pendingBalanceZmw => _pendingBalanceZmw;
  double get lifetimeEarningsZmw => _lifetimeEarningsZmw;

  List<ArtistPortalRelease> get releases => List.unmodifiable(_releases);
  List<ArtistPortalPayoutRecord> get payouts => List.unmodifiable(_payouts);
  List<ArtistPortalEvent> get events => List.unmodifiable(_events);
  List<ArtistPortalFanMessage> get fanMessages =>
      List.unmodifiable(_fanMessages);
  List<ArtistPortalTeamMember> get teamMembers =>
      List.unmodifiable(_teamMembers);

  static List<ArtistPortalRelease> _initialReleases() => [
        const ArtistPortalRelease(
          id: 'rel_komando',
          title: 'Komando (Deluxe LP)',
          type: 'Album',
          status: 'Live',
          releaseDateLabel: '14 Oct 2025',
          isrcCode: 'ZM-DND-25-00104',
          genre: 'Afro-Pop / Kalindula',
          streams: 6840000,
          saves: 142300,
          pitchedToEditorial: true,
          artworkUrl: defaultCoverUrl,
          trackTitles: [
            'Aweah (Acoustic VIP)',
            'Komando',
            'Try Again (feat. Abel Chungu)',
            'So Chabe',
          ],
        ),
        const ArtistPortalRelease(
          id: 'rel_aweah_vip',
          title: 'Aweah (Acoustic VIP)',
          type: 'Single',
          status: 'Live',
          releaseDateLabel: '02 Feb 2026',
          isrcCode: 'ZM-DND-26-00018',
          genre: 'Afro-Soul',
          streams: 4820000,
          saves: 98400,
          pitchedToEditorial: true,
          artworkUrl: altCoverUrl,
          trackTitles: ['Aweah (Acoustic VIP)'],
        ),
        const ArtistPortalRelease(
          id: 'rel_lusaka_rain',
          title: 'Lusaka After Rain',
          type: 'EP',
          status: 'Scheduled',
          releaseDateLabel: '05 Dec 2026',
          isrcCode: 'ZM-DND-26-00219',
          genre: 'Afrofusion',
          streams: 0,
          saves: 18400,
          pitchedToEditorial: false,
          artworkUrl: defaultCoverUrl,
          trackTitles: ['Lusaka After Rain', 'Copperbelt Morning', 'Ndola Drive'],
        ),
      ];

  static List<ArtistPortalPayoutRecord> _initialPayouts() => [
        const ArtistPortalPayoutRecord(
          id: 'pay_1',
          reference: 'DND-PAY-90412',
          method: 'MTN MoMo',
          destination: '+260 966537340',
          amountZmw: 24500.00,
          dateLabel: '01 Nov 2026',
          status: 'Paid',
        ),
        const ArtistPortalPayoutRecord(
          id: 'pay_2',
          reference: 'DND-PAY-88103',
          method: 'Airtel Money',
          destination: '+260 971838038',
          amountZmw: 18200.00,
          dateLabel: '01 Oct 2026',
          status: 'Paid',
        ),
      ];

  static List<ArtistPortalEvent> _initialEvents() => [
        const ArtistPortalEvent(
          id: 'evt_1',
          title: 'Global Unite Stadium Concert',
          cityVenue: 'Heroes Stadium • Lusaka',
          dateLabel: '18 Dec 2026',
          ticketsSold: 18400,
          capacity: 25000,
          ticketPriceZmw: 250,
        ),
        const ArtistPortalEvent(
          id: 'evt_2',
          title: 'Copperbelt Live Unplugged',
          cityVenue: 'Arthur Davies • Kitwe',
          dateLabel: '09 Jan 2027',
          ticketsSold: 6200,
          capacity: 9000,
          ticketPriceZmw: 180,
        ),
      ];

  static List<ArtistPortalFanMessage> _initialFanMessages() => [
        const ArtistPortalFanMessage(
          id: 'fan_1',
          fanName: 'Mutale K.',
          city: 'Kitwe',
          message:
              'Aweah Acoustic VIP has been my morning commute anthem all month!',
          timeAgo: '14m ago',
          isPinned: true,
        ),
        const ArtistPortalFanMessage(
          id: 'fan_2',
          fanName: 'Thandiwe M.',
          city: 'Lusaka',
          message: 'Will Lusaka After Rain have a live band visualizer on Dunda?',
          timeAgo: '1h ago',
        ),
        const ArtistPortalFanMessage(
          id: 'fan_3',
          fanName: 'Bwalya_99',
          city: 'Ndola',
          message: 'Already grabbed 4 VIP tickets for the Copperbelt show!',
          timeAgo: '3h ago',
        ),
      ];

  static List<ArtistPortalTeamMember> _initialTeamMembers() => [
        const ArtistPortalTeamMember(
          id: 'tm_1',
          name: 'Yo Maps (Primary Artist)',
          role: 'Artist Owner',
          email: 'artist@yomapsmusic.zm',
        ),
        const ArtistPortalTeamMember(
          id: 'tm_2',
          name: 'Mr Stash',
          role: 'Lead Producer',
          email: 'stash@kalandanya.zm',
        ),
        const ArtistPortalTeamMember(
          id: 'tm_3',
          name: 'Mwansa Chileshe',
          role: 'Day-to-Day Manager',
          email: 'management@dunda.fm',
        ),
      ];

  void setPeriod(String period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    switch (period) {
      case '7D':
        _monthlyListeners = 218400;
        _totalStreams = 3940200;
        _playlistAdds = 24800;
        break;
      case '90D':
        _monthlyListeners = 940500;
        _totalStreams = 42100500;
        _playlistAdds = 268400;
        break;
      case 'All Time':
        _monthlyListeners = 1420000;
        _totalStreams = 128400000;
        _playlistAdds = 812900;
        break;
      default:
        _monthlyListeners = 684200;
        _totalStreams = 14820400;
        _playlistAdds = 92410;
    }
    notifyListeners();
  }

  ArtistPortalRelease submitNewRelease({
    required String title,
    required String type,
    required String genre,
    required String releaseDateLabel,
    required bool explicit,
    required bool pitchToEditorial,
    List<String> trackTitles = const [],
  }) {
    final nextNum = 300 + _releases.length + 1;
    final cleanTitle = title.trim().isEmpty ? 'Untitled Release' : title.trim();
    final created = ArtistPortalRelease(
      id: 'rel_${DateTime.now().millisecondsSinceEpoch}_${_releases.length}',
      title: cleanTitle,
      type: type,
      status: pitchToEditorial ? 'Scheduled' : 'In Review',
      releaseDateLabel:
          releaseDateLabel.trim().isEmpty ? '20 Dec 2026' : releaseDateLabel.trim(),
      isrcCode: 'ZM-DND-26-00$nextNum',
      genre: genre,
      streams: 0,
      saves: 0,
      explicit: explicit,
      pitchedToEditorial: pitchToEditorial,
      artworkUrl: _releases.length.isEven ? altCoverUrl : defaultCoverUrl,
      trackTitles:
          trackTitles.isEmpty ? [cleanTitle] : List<String>.from(trackTitles),
    );
    _releases = [created, ..._releases];
    notifyListeners();
    return created;
  }

  void toggleReleasePitch(String releaseId) {
    _releases = [
      for (final r in _releases)
        if (r.id == releaseId)
          r.copyWith(pitchedToEditorial: !r.pitchedToEditorial)
        else
          r,
    ];
    notifyListeners();
  }

  String? requestPayout({
    required String method,
    required String destination,
    required double amountZmw,
  }) {
    final cleanDest = destination.trim();
    if (cleanDest.isEmpty) {
      return 'Enter a valid destination number or account.';
    }
    if (amountZmw <= 0) {
      return 'Enter a withdrawal amount greater than K0.';
    }
    if (amountZmw > _availableBalanceZmw) {
      return 'Amount exceeds your available balance (K ${_availableBalanceZmw.toStringAsFixed(2)}).';
    }
    _availableBalanceZmw -= amountZmw;
    _pendingBalanceZmw += amountZmw;
    final record = ArtistPortalPayoutRecord(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      reference: 'DND-PAY-${91000 + _payouts.length}',
      method: method,
      destination: cleanDest,
      amountZmw: amountZmw,
      dateLabel: 'Today',
      status: 'Processing',
    );
    _payouts = [record, ..._payouts];
    notifyListeners();
    return null;
  }

  void addLiveEvent({
    required String title,
    required String cityVenue,
    required String dateLabel,
    required int capacity,
    required int ticketPriceZmw,
  }) {
    final created = ArtistPortalEvent(
      id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      cityVenue: cityVenue.trim(),
      dateLabel: dateLabel.trim(),
      ticketsSold: 0,
      capacity: capacity > 0 ? capacity : 1000,
      ticketPriceZmw: ticketPriceZmw > 0 ? ticketPriceZmw : 100,
    );
    _events = [created, ..._events];
    notifyListeners();
  }

  void togglePinFanMessage(String id) {
    _fanMessages = [
      for (final msg in _fanMessages)
        if (msg.id == id) msg.copyWith(isPinned: !msg.isPinned) else msg,
    ];
    notifyListeners();
  }

  void replyToFanMessage(String id, String reply) {
    final clean = reply.trim();
    if (clean.isEmpty) return;
    _fanMessages = [
      for (final msg in _fanMessages)
        if (msg.id == id) msg.copyWith(replyText: clean) else msg,
    ];
    notifyListeners();
  }

  void inviteTeamMember({
    required String name,
    required String role,
    required String email,
  }) {
    final created = ArtistPortalTeamMember(
      id: 'tm_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      role: role.trim(),
      email: email.trim(),
    );
    _teamMembers = [..._teamMembers, created];
    notifyListeners();
  }

  void removeTeamMember(String id) {
    _teamMembers = _teamMembers.where((m) => m.id != id).toList();
    notifyListeners();
  }

  void updateProfile({
    required String artistName,
    required String bio,
    required String city,
    required String bookingEmail,
  }) {
    if (artistName.trim().isNotEmpty) _artistName = artistName.trim();
    if (bio.trim().isNotEmpty) _bio = bio.trim();
    if (city.trim().isNotEmpty) _city = city.trim();
    if (bookingEmail.trim().isNotEmpty) _bookingEmail = bookingEmail.trim();
    notifyListeners();
  }

  void resetToDefaults() {
    _artistName = 'Yo Maps';
    _artistHandle = '@yomaps_official';
    _city = 'Lusaka, Zambia';
    _bookingEmail = 'bookings@yomapsmusic.zm';
    _bio =
        'Multi-award-winning Zambian Afro-Pop singer, songwriter, and studio producer blending live Kalindula harmonies with modern street drums.';
    _isVerified = true;
    _selectedPeriod = '28D';
    _liveListenersNow = 1842;
    _monthlyListeners = 684200;
    _totalStreams = 14820400;
    _playlistAdds = 92410;
    _availableBalanceZmw = 48920.00;
    _pendingBalanceZmw = 12450.00;
    _lifetimeEarningsZmw = 318640.00;
    _releases = _initialReleases();
    _payouts = _initialPayouts();
    _events = _initialEvents();
    _fanMessages = _initialFanMessages();
    _teamMembers = _initialTeamMembers();
    notifyListeners();
  }
}
