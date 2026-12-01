import 'package:flutter_bloc/flutter_bloc.dart';

/// A separate state class is unnecessary for a single value.
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void increment() => emit(state + 1);
}
