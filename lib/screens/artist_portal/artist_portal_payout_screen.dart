import 'package:flutter/material.dart';
import '../../main.dart';
import '../../state/artist_portal_controller.dart';

/// Artist Portal: Royalty Payout & Withdrawal Screen (/artist-portal/payout).
class DundaArtistPayoutScreen extends StatefulWidget {
  const DundaArtistPayoutScreen({super.key});

  @override
  State<DundaArtistPayoutScreen> createState() =>
      _DundaArtistPayoutScreenState();
}

class _DundaArtistPayoutScreenState extends State<DundaArtistPayoutScreen> {
  final ArtistPortalController _portal = ArtistPortalController.instance;
  final TextEditingController _destController =
      TextEditingController(text: '+260 966537340');
  final TextEditingController _amountController =
      TextEditingController(text: '5000');

  String _method = 'MTN MoMo';
  String? _error;

  static const List<String> _methods = [
    'MTN MoMo',
    'Airtel Money',
    'Zanaco Bank Transfer',
  ];

  @override
  void dispose() {
    _destController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _confirmPayout() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final err = _portal.requestPayout(
      method: _method,
      destination: _destController.text,
      amountZmw: amount,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Payout of K ${amount.toStringAsFixed(2)} queued via $_method',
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
          'Withdraw Royalties',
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
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.border.withValues(alpha: 0.7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AVAILABLE TO WITHDRAW',
                        style: DundaTypography.labelSm(color: p.onSurfaceVariant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'K ${_portal.availableBalanceZmw.toStringAsFixed(2)}',
                        style: DundaTypography.headlineLg(color: p.onSurface),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Payout Method',
                  style: DundaTypography.titleSm(color: p.onSurface),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in _methods)
                      ChoiceChip(
                        label: Text(m),
                        selected: _method == m,
                        onSelected: (_) => setState(() => _method = m),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _destController,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Destination Mobile / Account',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('payout_amount_field'),
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  style: DundaTypography.bodyMd(color: p.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Amount (ZMW)',
                    filled: true,
                    fillColor: p.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final frac in const [
                      ('25%', 0.25),
                      ('50%', 0.50),
                      ('Max', 1.0),
                    ])
                      ActionChip(
                        label: Text(frac.$1),
                        onPressed: () {
                          final val = (_portal.availableBalanceZmw * frac.$2)
                              .toStringAsFixed(0);
                          _amountController.text = val;
                        },
                      ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: DundaTypography.bodySm(color: DundaColors.error),
                  ),
                ],
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PressableScaleButton(
            key: const Key('confirm_payout_button'),
            pressedScale: 0.96,
            onTap: _confirmPayout,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: p.primary,
                borderRadius: BorderRadius.circular(9999),
              ),
              alignment: Alignment.center,
              child: Text(
                'Confirm Withdrawal',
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
