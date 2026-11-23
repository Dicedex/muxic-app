import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';

/// Artist Portal: Fan Club Inbox & Shoutouts Screen (/artist-portal/fans).
class DundaArtistFanInboxScreen extends StatefulWidget {
  const DundaArtistFanInboxScreen({super.key});

  @override
  State<DundaArtistFanInboxScreen> createState() =>
      _DundaArtistFanInboxScreenState();
}

class _DundaArtistFanInboxScreenState extends State<DundaArtistFanInboxScreen> {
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

  void _openReplySheet(ArtistPortalFanMessage msg) {
    final p = DundaPalette.of(context);
    final ctrl = TextEditingController(text: msg.replyText ?? '');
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
                  'Reply to ${msg.fanName}',
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ctrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Write a personal shoutout back...',
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    _portal.replyToFanMessage(msg.id, ctrl.text);
                    Navigator.of(sheetCtx).pop();
                  },
                  child: const Text('Send Reply'),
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
          'Fan Inbox & Shoutouts',
          style: DundaTypography.headlineMd(color: p.onSurface),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _portal.fanMessages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, idx) {
          final msg = _portal.fanMessages[idx];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: p.accentSoft,
                      child: Text(
                        msg.fanName.substring(0, 1),
                        style: DundaTypography.labelMd(color: p.accent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${msg.fanName} • ${msg.city}',
                            style: DundaTypography.titleSm(color: p.onSurface),
                          ),
                          Text(
                            msg.timeAgo,
                            style: DundaTypography.labelSm(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _portal.togglePinFanMessage(msg.id),
                      icon: Icon(
                        msg.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        color: msg.isPinned ? p.primary : p.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  msg.message,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                ),
                if (msg.replyText != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.cardElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Artist Reply: ${msg.replyText}',
                      style: DundaTypography.bodySm(color: p.primary),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _openReplySheet(msg),
                    icon: const Icon(Icons.reply_rounded, size: 16),
                    label: Text(msg.replyText == null ? 'Reply' : 'Edit Reply'),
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
