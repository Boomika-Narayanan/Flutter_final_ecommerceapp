import 'package:flutter/material.dart';

class OfferWidget extends StatelessWidget {
  const OfferWidget({
    required this.name,
    required this.price,
    super.key,
  });

  final String name;
  final double price;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Offer of the Day'),
            Text(name),
            Text('Rs ${price.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }
}
