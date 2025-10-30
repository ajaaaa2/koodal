import 'package:flutter_bloc/flutter_bloc.dart';

// This Cubit simply holds an integer (the current page index)
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0); // Initial state is index 0 (Home)

  // Call this to change the page
  void navigateTo(int index) => emit(index);
}
