import 'package:flutter/material.dart';

import 'card_details.dart';

class CardPreview extends StatefulWidget {
  final CardDetails? cardDetails;
  const CardPreview({super.key, this.cardDetails});

  @override
  State<CardPreview> createState() => _CardPreviewState();
}

class _CardPreviewState extends State<CardPreview> {
  @override
  Widget build(BuildContext context) {
    debugPrint('valid..... ${widget.cardDetails!.isValid}');
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: widget.cardDetails!.isValid
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Card Number: ${widget.cardDetails!.maskedCardNumber}',
                              ),
                              Text(
                                'Expiry: ${widget.cardDetails!.expiryDate ?? '-'}',
                              ),
                              if (widget.cardDetails!.cardHolderName != null)
                                Text(
                                  'Name: ${widget.cardDetails!.cardHolderName}',
                                ),
                            ],
                          )
                        : Text(
                            widget.cardDetails!.error ?? 'Invalid card',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
