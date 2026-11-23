import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';

/// Artist Portal: Upload & Distribute Release Screen (/artist-portal/upload).
class DundaArtistUploadReleaseScreen extends StatefulWidget {
  const DundaArtistUploadReleaseScreen({super.key});

  @override
  State<DundaArtistUploadReleaseScreen> createState() =>
      _DundaArtistUploadReleaseScreenState();
}

class _DundaArtistUploadReleaseScreenState
    extends State<DundaArtistUploadReleaseScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _releaseDateController =
      TextEditingController(text: '24 Dec 2026');
  final TextEditingController _tracksController = TextEditingController();

  String _releaseType = 'Single';
  String _genre = 'Afro-Pop / Kalindula';
  bool _explicit = false;
  bool _pitchToEditorial = true;
  bool _masterUploaded = true;
  String? _error;

  static const List<String> _types = ['Single', 'EP', 'Album'];
  static const List<String> _genres = [
    'Afro-Pop / Kalindula',
    'Zed Hip-Hop / Drill',
    'Amapiano Groove',
    'Gospel & Uplift',
    'Afro-Soul / R&B',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _releaseDateController.dispose();
    _tracksController.dispose();
    super.dispose();
  }

  void _submitRelease() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Enter a release title before submitting.');
      return;
    }
    final tracks = _tracksController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final created = ArtistPortalController.instance.submitNewRelease(
      title: title,
      type: _releaseType,
      genre: _genre,
      releaseDateLabel: _releaseDateController.text,
      explicit: _explicit,
      pitchToEditorial: _pitchToEditorial,
      trackTitles: tracks,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${created.title}" submitted (${created.isrcCode})',
        ),
      ),
    );
    Navigator.of(context).pop();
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
          'Distribute Release',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Release Format',
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in _types)
                      ChoiceChip(
                        label: Text(type),
                        selected: _releaseType == type,
                        onSelected: (_) => setState(() => _releaseType = type),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('upload_release_title_field'),
                  controller: _titleController,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Release Title',
                    hintText: 'e.g. Lusaka Skyline',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _genre,
                  decoration: InputDecoration(
                    labelText: 'Primary Genre',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    for (final g in _genres)
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _genre = val);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _releaseDateController,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Target Release Date',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _tracksController,
                  maxLines: 3,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Tracklist (one track per line)',
                    hintText: 'Track 1\nTrack 2',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: p.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: p.border.withValues(alpha: 0.7)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '24-bit WAV Master Attached',
                            style: DundaTypography.bodyMd(color: p.onSurface),
                          ),
                          subtitle: Text(
                            'Auto-transcodes HQ FLAC + Ultra-Lite AAC',
                            style: DundaTypography.bodySm(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                          value: _masterUploaded,
                          onChanged: (v) => setState(() => _masterUploaded = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Explicit Content Advisory',
                            style: DundaTypography.bodyMd(color: p.onSurface),
                          ),
                          value: _explicit,
                          onChanged: (v) => setState(() => _explicit = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Pitch to Dunda Editorial Playlists',
                            style: DundaTypography.bodyMd(color: p.onSurface),
                          ),
                          value: _pitchToEditorial,
                          onChanged: (v) =>
                              setState(() => _pitchToEditorial = v),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: DundaTypography.bodySm(color: DundaColors.error),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PressableScaleButton(
            key: const Key('submit_release_button'),
            pressedScale: 0.96,
            onTap: _submitRelease,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: p.primary,
                borderRadius: BorderRadius.circular(9999),
              ),
              alignment: Alignment.center,
              child: Text(
                'Submit Release for Distribution',
                style: DundaTypography.titleSm(
                  color: p.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
