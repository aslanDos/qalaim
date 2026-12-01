import 'package:flutter/material.dart';

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({this.error, this.notice, super.key});

  final String? error;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final message = error ?? notice;
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: TextStyle(
            color: error == null
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    );
  }
}
