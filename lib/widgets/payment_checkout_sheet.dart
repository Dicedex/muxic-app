import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import 'dunda_motion.dart';
import 'library_toggle_button.dart';

/// Opens a 3-step interactive checkout flow:
/// 1) Payment Method & Phone Number entry
/// 2) Payment Confirmation summary
/// 3) Official Transaction Receipt
Future<void> showDundaPaymentCheckout(
  BuildContext context, {
  required String itemTitle,
  required String itemSubtitle,
  required String priceLabel,
  String initialMethod = 'MTN MoMo',
  VoidCallback? onConfirmed,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: DundaPalette.of(context).cardElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => _DundaPaymentCheckoutSheet(
      itemTitle: itemTitle,
      itemSubtitle: itemSubtitle,
      priceLabel: priceLabel,
      initialMethod: initialMethod,
      onConfirmed: onConfirmed,
    ),
  );
}

class _DundaPaymentCheckoutSheet extends StatefulWidget {
  final String itemTitle;
  final String itemSubtitle;
  final String priceLabel;
  final String initialMethod;
  final VoidCallback? onConfirmed;

  const _DundaPaymentCheckoutSheet({
    required this.itemTitle,
    required this.itemSubtitle,
    required this.priceLabel,
    required this.initialMethod,
    this.onConfirmed,
  });

  @override
  State<_DundaPaymentCheckoutSheet> createState() =>
      _DundaPaymentCheckoutSheetState();
}

class _DundaPaymentCheckoutSheetState
    extends State<_DundaPaymentCheckoutSheet> {
  static const List<String> _providers = [
    'MTN MoMo',
    'Airtel Money',
    'Zamtel Kwacha',
    'Visa / Card',
  ];

  late final TextEditingController _phoneController;
  late String _selectedProvider;
  int _step = 0; // 0 = phone & provider, 1 = confirm, 2 = receipt
  String? _validationError;
  late final String _receiptId;

  @override
  void initState() {
    super.initState();
    final state = DundaStateController.instance;
    _phoneController = TextEditingController(text: state.userPhone);
    _selectedProvider = _providers.firstWhere(
      (p) => widget.initialMethod.toLowerCase().contains(
            p.split(' ').first.toLowerCase(),
          ),
      orElse: () => _providers.first,
    );
    final stamp = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    _receiptId = 'DND-2025-$stamp';
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _detectNetworkHint(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.contains('96') || digits.contains('76')) return 'MTN Network';
    if (digits.contains('97') || digits.contains('77')) return 'Airtel Network';
    if (digits.contains('95') || digits.contains('75')) return 'Zamtel Network';
    return 'Verified Account';
  }

  void _proceedToConfirm() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (_selectedProvider != 'Visa / Card' && digits.length < 9) {
      setState(() {
        _validationError = 'Enter a valid mobile money number (at least 9 digits).';
      });
      return;
    }
    setState(() {
      _validationError = null;
      _step = 1;
    });
  }

  void _completePayment() {
    widget.onConfirmed?.call();
    setState(() {
      _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + bottomPadding + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DundaColors.outlineVariant.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _step == 0
                        ? 'Payment Details'
                        : _step == 1
                            ? 'Confirm Payment'
                            : 'Payment Receipt',
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _buildStepIndicator(),
            const SizedBox(height: 16),
            if (_step == 0) _buildDetailsStep(),
            if (_step == 1) _buildConfirmStep(),
            if (_step == 2) _buildReceiptStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    const labels = ['1. Phone', '2. Confirm', '3. Receipt'];
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: i == _step
                    ? DundaColors.secondary
                    : (i < _step
                        ? DundaColors.primaryContainer
                        : DundaColors.surface),
                borderRadius: BorderRadius.circular(9999),
              ),
              alignment: Alignment.center,
              child: Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: i == _step
                      ? DundaColors.primary
                      : (i < _step
                          ? DundaColors.secondary
                          : DundaColors.onSurfaceVariant),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DundaColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: DundaColors.surfaceDim.withValues(alpha: 0.8),
        ),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DundaColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: DundaColors.secondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.itemTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.titleSm(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  widget.itemSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            widget.priceLabel,
            style: DundaTypography.headlineMd(
              color: DundaColors.secondary,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSummaryBox(),
        const SizedBox(height: 16),
        Text(
          'Select Provider',
          style: DundaTypography.labelMd(
            color: DundaColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _providers.map((provider) {
            final selected = provider == _selectedProvider;
            return ChoiceChip(
              label: Text(provider),
              selected: selected,
              selectedColor: DundaColors.secondary,
              backgroundColor: DundaColors.surface,
              labelStyle: DundaTypography.labelMd(
                color: selected ? DundaColors.onPrimary : DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
              onSelected: (_) => setState(() => _selectedProvider = provider),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          _selectedProvider == 'Visa / Card'
              ? 'Cardholder Phone Number'
              : 'Mobile Money Phone Number',
          style: DundaTypography.labelMd(
            color: DundaColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const Key('checkout_phone_field'),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          onChanged: (_) {
            if (_validationError != null) {
              setState(() => _validationError = null);
            } else {
              setState(() {});
            }
          },
          style: DundaTypography.bodyMd(color: DundaColors.onSurface),
          decoration: InputDecoration(
            hintText: '+260 97 ...',
            prefixIcon: const Icon(
              Icons.phone_rounded,
              color: DundaColors.secondary,
              size: 20,
            ),
            suffixText: _detectNetworkHint(_phoneController.text),
            suffixStyle: DundaTypography.labelSm(
              color: DundaColors.secondary,
              fontWeight: FontWeight.w700,
            ),
            filled: true,
            fillColor: DundaColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: DundaColors.surfaceDim),
            ),
          ),
        ),
        if (_validationError != null) ...[
          const SizedBox(height: 6),
          Text(
            _validationError!,
            style: DundaTypography.bodySm(color: DundaColors.error),
          ),
        ],
        const SizedBox(height: 18),
        PressableScaleButton(
          key: const Key('checkout_continue_button'),
          pressedScale: 0.97,
          onTap: _proceedToConfirm,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: DundaColors.secondary,
              borderRadius: BorderRadius.circular(9999),
            ),
            alignment: Alignment.center,
            child: Text(
              'Continue to Confirmation',
              style: DundaTypography.titleSm(
                color: DundaColors.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmStep() {
    final phone = _phoneController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSummaryBox(),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DundaColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.8),
            ),
          ),
          child: Column(
            children: [
              _receiptRow('Provider', _selectedProvider),
              const Divider(height: 16),
              _receiptRow('Phone / Account', phone),
              const Divider(height: 16),
              _receiptRow('Transaction Fee', 'K0.00'),
              const Divider(height: 16),
              _receiptRow('Total Due', widget.priceLabel, emphasize: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 16,
              color: DundaColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Confirming sends a secure approval prompt to $phone. Dunda never asks for or stores your PIN.',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step = 0),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
                child: Text(
                  'Edit Phone',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: PressableScaleButton(
                key: const Key('checkout_confirm_pay_button'),
                pressedScale: 0.97,
                onTap: _completePayment,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Confirm & Pay ${widget.priceLabel}',
                    style: DundaTypography.titleSm(
                      color: DundaColors.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReceiptStep() {
    final phone = _phoneController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DundaColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: DundaColors.secondary.withValues(alpha: 0.25),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: DundaColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: DundaColors.secondary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Payment Confirmed',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.itemTitle} is now active on your account',
                textAlign: TextAlign.center,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              _receiptRow('Receipt ID', _receiptId),
              const Divider(height: 14),
              _receiptRow('Paid Via', '$_selectedProvider ($phone)'),
              const Divider(height: 14),
              _receiptRow('Item', widget.itemTitle),
              const Divider(height: 14),
              _receiptRow('Total Paid', widget.priceLabel, emphasize: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  showDundaToast(context, 'Receipt $_receiptId saved');
                },
                icon: const Icon(
                  Icons.download_outlined,
                  size: 18,
                  color: DundaColors.onSurface,
                ),
                label: Text(
                  'Save Receipt',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PressableScaleButton(
                key: const Key('checkout_done_button'),
                pressedScale: 0.97,
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Done',
                    style: DundaTypography.titleSm(
                      color: DundaColors.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _receiptRow(String label, String value, {bool emphasize = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: DundaTypography.bodySm(color: DundaColors.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: DundaTypography.bodyMd(
              color: emphasize ? DundaColors.secondary : DundaColors.onSurface,
            ).copyWith(
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
