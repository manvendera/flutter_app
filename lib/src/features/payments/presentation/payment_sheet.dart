import 'package:flutter/material.dart';

class PaymentSheet extends StatefulWidget {
  const PaymentSheet({super.key, required this.amount});
  final double amount;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  bool _busy = false;
  String _method = 'upi';

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pay ₹${widget.amount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'upi', label: Text('UPI')),
              ButtonSegment(value: 'card', label: Text('Card')),
              ButtonSegment(value: 'netbanking', label: Text('Net Banking')),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() => _method = s.first),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Demo payment.\n\nTo go production: implement Stripe/Razorpay/PayPal in a `PaymentGateway` '
                'interface and call your backend to create/verify payment intents + store transactions.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await Future<void>.delayed(const Duration(milliseconds: 900));
                    if (!context.mounted) return;
                    Navigator.of(context).pop(true);
                  },
            child: Text(_busy ? 'Processing...' : 'Pay now'),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

