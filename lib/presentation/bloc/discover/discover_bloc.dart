// lib/presentation/bloc/discover/discover_bloc.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter_application_1/core/services/auth_storage.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/data/models/user_model.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_event.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:rxdart/rxdart.dart'; // You may need to add this to pubspec.yaml for debouncing



class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();

  DiscoverBloc() : super(DiscoverInitial()) {
    on<SearchUsersEvent>(
      _onSearchUsers,
      // Add debounce to prevent API calls on every keystroke
      transformer: (events, mapper) => events
          .debounceTime(const Duration(milliseconds: 500))
          .switchMap(mapper),
    );
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<DiscoverState> emit,
  ) async {
    if (event.query.isEmpty) {
      return emit(DiscoverInitial()); // Clear results if query is empty
    }
    emit(DiscoverLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(const DiscoverError('Not authenticated'));

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/users/search?q=${event.query}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final users = data.map((json) => UserModel.fromJson(json)).toList();
        emit(DiscoverLoaded(users));
      } else {
        emit(DiscoverError(
            jsonDecode(response.body)['message'] ?? 'Search failed'));
      }
    } catch (e) {
      emit(DiscoverError(e.toString()));
    }
  }
}