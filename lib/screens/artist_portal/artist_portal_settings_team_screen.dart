import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';

/// Artist Portal: Artist Identity & Booking Settings (/artist-portal/settings).
class DundaArtistPortalSettingsScreen extends StatefulWidget {
  const DundaArtistPortalSettingsScreen({super.key});

  @override
  State<DundaArtistPortalSettingsScreen> createState() =>
      _DundaArtistPortalSettingsScreenState();
}

class _DundaArtistPortalSettingsScreenState
    extends State<DundaArtistPortalSettingsScreen> {
  final ArtistPortalController _portal = ArtistPortalController.instance;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: _portal.artistName);
    _cityCtrl = TextEditingController(text: _portal.city);
    _emailCtrl = TextEditingController(text: _portal.bookingEmail);
    _bioCtrl = TextEditingController(text: _portal.bio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _emailCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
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
          'Artist Identity & Settings',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Artist Name'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'Home City'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _emailCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Bookings & Press Email'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _bioCtrl,
                  maxLines: 4,
                  decoration:
                      const InputDecoration(labelText: 'Public Artist Bio'),
                ),
                const SizedBox(height: 22),
                PressableScaleButton(
                  pressedScale: 0.96,
                  onTap: () {
                    _portal.updateProfile(
                      artistName: _nameCtrl.text,
                      bio: _bioCtrl.text,
                      city: _cityCtrl.text,
                      bookingEmail: _emailCtrl.text,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Artist portal profile saved'),
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: p.primary,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Save Artist Profile',
                      style: DundaTypography.titleSm(
                        color: p.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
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

/// Artist Portal: Managers, Producers & Label Team Screen (/artist-portal/team).
class DundaArtistTeamScreen extends StatefulWidget {
  const DundaArtistTeamScreen({super.key});

  @override
  State<DundaArtistTeamScreen> createState() => _DundaArtistTeamScreenState();
}

class _DundaArtistTeamScreenState extends State<DundaArtistTeamScreen> {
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

  void _openInviteDialog() {
    final p = DundaPalette.of(context);
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String role = 'Manager';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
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
                      'Invite Team Collaborator',
                      style: DundaTypography.titleSm(color: p.onSurface),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      items: const [
                        DropdownMenuItem(
                          value: 'Manager',
                          child: Text('Manager'),
                        ),
                        DropdownMenuItem(
                          value: 'Producer',
                          child: Text('Producer'),
                        ),
                        DropdownMenuItem(
                          value: 'Label Admin',
                          child: Text('Label Admin'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setLocal(() => role = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty ||
                            emailCtrl.text.trim().isEmpty) {
                          return;
                        }
                        _portal.inviteTeamMember(
                          name: nameCtrl.text,
                          role: role,
                          email: emailCtrl.text,
                        );
                        Navigator.of(sheetCtx).pop();
                      },
                      child: const Text('Send Team Invite'),
                    ),
                  ],
                ),
              ),
            );
          },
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
          'Label & Team Access',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
        actions: [
          IconButton(
            onPressed: _openInviteDialog,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Invite Team Member',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _portal.teamMembers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, idx) {
          final member = _portal.teamMembers[idx];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.7)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: p.accentSoft,
                  child: Icon(Icons.person_rounded, color: p.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: DundaTypography.titleSm(color: p.onSurface),
                      ),
                      Text(
                        '${member.role} • ${member.email}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (idx > 0)
                  IconButton(
                    onPressed: () => _portal.removeTeamMember(member.id),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: DundaColors.error,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
