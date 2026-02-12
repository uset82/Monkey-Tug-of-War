import 'package:flutter/material.dart';

class Keypad extends StatelessWidget {
  final Function(String) onKeyPressed;

  const Keypad({super.key, required this.onKeyPressed});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKey(context, '1'),
            _buildKey(context, '2'),
            _buildKey(context, '3'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKey(context, '4'),
            _buildKey(context, '5'),
            _buildKey(context, '6'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKey(context, '7'),
            _buildKey(context, '8'),
            _buildKey(context, '9'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKey(context, 'DEL', isAction: true),
            _buildKey(context, '0'),
            _buildKey(context, 'SUBMIT', isSubmit: true),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(BuildContext context, String key, {bool isAction = false, bool isSubmit = false}) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        width: 72,
        height: 56,
        child: ElevatedButton(
          onPressed: () => onKeyPressed(key),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSubmit
                ? Colors.green
                : isAction
                    ? Colors.orange
                    : Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
          ),
          child: isAction
              ? Icon(key == 'DEL' ? Icons.backspace_outlined : Icons.check, size: 28)
              : Text(key, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
