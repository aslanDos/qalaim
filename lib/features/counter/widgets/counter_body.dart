import 'package:flutter/material.dart';

class CounterBody extends StatelessWidget {
  const CounterBody({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('You have pushed the button this many times:'),
          Text('$count', style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
