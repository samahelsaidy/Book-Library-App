import 'package:flutter/material.dart';

// "Book Library App" wordmark, used on Login and Sign Up.
// Two-tone like the reference: a light tan first word + a bold dark rest.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  static const _tan = Color(0xFFC8946B);

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 22,
          letterSpacing: 0.2,
        );

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(
            text: 'Book ',
            style: TextStyle(color: _tan, fontWeight: FontWeight.w500),
          ),
          const TextSpan(text: 'Library App'),
        ],
      ),
    );
  }
}
