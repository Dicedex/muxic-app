import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';

/// Artist Portal: Tours, Live Shows & Ticket Sales Screen (/artist-portal/events).
class DundaArtistEventsScreen extends StatefulWidget {
  const DundaArtistEventsScreen({super.key});

  @override
  State<DundaArtistEventsScreen> createState() =>
      _DundaArtistEventsScreenState();
}

class _DundaArtistEventsScreenState extends State<DundaArtistEventsScreen> {
  final ArtistPortalController _portal = ArtistPortalController.instance;

  @override
  void initState() {
    super.initState();
    _portal.addListener(_onChanged);
  }

  @override
  void dispose() {
    _portal.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _openAddEventDialog() {
    final p = DundaPalette.of(context);
    final titleCtrl = TextEditingController();
    final venueCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '14 Feb 2027');
    final priceCtrl = TextEditingController(text: '200');
    final capCtrl = TextEditingController(text: '5000');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Announce New Live Show',
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Show Title'),
                ),
                TextField(
                  controller: venueCtrl,
                  decoration:
                      const InputDecoration(labelText: 'City & Venue'),
                ),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: 'Event Date'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Ticket (ZMW)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: capCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Capacity'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    _portal.addLiveEvent(
                      title: titleCtrl.text,
                      cityVenue: venueCtrl.text.trim().isEmpty
                          ? 'Lusaka Showgrounds'
                          : venueCtrl.text,
                      dateLabel: dateCtrl.text,
                      capacity: int.tryParse(capCtrl.text) ?? 2500,
                      ticketPriceZmw: int.tryParse(priceCtrl.text) ?? 200,
                    );
                    Navigator.of(sheetCtx).pop();
                  },
                  child: const Text('Publish Event & Tickets'),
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
    final p = DundaPalette.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      appBar: AppBar(
        backgroundColor: p.surface,
        foregroundColor: p.onSurface,
        elevation: 0,
        title: Text(
          'Shows & Live Tickets',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
        actions: [
          IconButton(
            key: const Key('artist_add_event_button'),
            onPressed: _openAddEventDialog,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Live Show',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _portal.events.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, idx) {
          final evt = _portal.events[idx];
          final progress =
              (evt.ticketsSold / evt.capacity).clamp(0.0, 1.0);
          final grossZmw = evt.ticketsSold * evt.ticketPriceZmw;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.confirmation_number_rounded, color: p.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        evt.title,
                        style: DundaTypography.titleSm(color: p.onSurface),
                      ),
                    ),
                    Text(
                      'K ${evt.ticketPriceZmw}',
                      style: DundaTypography.labelMd(color: p.accent),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${evt.cityVenue} • ${evt.dateLabel}',
                  style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: p.cardElevated,
                    color: p.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${evt.ticketsSold} / ${evt.capacity} tickets sold',
                      style: DundaTypography.labelSm(
                        color: p.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Gross K $grossZmw',
                      style: DundaTypography.labelSm(color: p.onSurface),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
