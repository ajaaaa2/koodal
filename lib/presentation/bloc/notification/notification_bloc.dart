// lib/presentation/bloc/notification/notification_bloc.dart
import 'dart:convert'; // <-- ADD
import 'package:flutter_application_1/core/services/auth_storage.dart'; // <-- ADD
import 'package:flutter_application_1/core/utils/constants.dart'; // <-- ADD
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/data/models/notification_model.dart';
import 'notification_event.dart';
import 'notification_state.dart';
import 'package:http/http.dart' as http; // <-- ADD

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  // --- 1. ADD HTTP CLIENT AND AUTH STORAGE ---
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();

  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
  }

  // --- 2. DELETE THE MOCK NOTIFICATION LIST ---
  // final List<NotificationModel> _allNotifications = [ ... ];

  // --- 3. REPLACE THE _onLoadNotifications METHOD ---
  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        return emit(const NotificationError('Not authenticated'));
      }

      // Call the new backend endpoint
      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/notifications'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Use the new fromJson factory
        final notifications =
            data.map((json) => NotificationModel.fromJson(json)).toList();
        
        emit(NotificationsLoaded(notifications));
      } else {
        emit(NotificationError(
            jsonDecode(response.body)['message'] ?? 'Failed to load notifications'));
      }
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }
}